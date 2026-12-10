// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.26;

import "../contracts/bubble/MpcCore.sol";
import {BubbleAddresses} from "../contracts/bubble/BubbleAddresses.sol";

/// The Foundry cheatcodes this test uses, so it needs no forge-std dependency.
interface Vm {
    function chainId(uint256 newChainId) external;
    function etch(address target, bytes calldata code) external;
    function expectRevert(bytes calldata revertData) external;
}

/// Stands in for a Bubble core contract: records the calldata of the last call and answers with a fixed word, or
/// reverts when told to.
contract RecordingCore {
    bytes public lastCall;
    bool public failNext;

    function setFailNext(bool fail) external {
        failNext = fail;
    }

    /// A view the wrapper reaches with a static call, so it cannot record: it echoes its arguments instead. A drifted
    /// selector would land in the fallback, which writes storage and so reverts under a static call.
    function releaseBlock(uint256 handle, address account) external pure returns (uint64) {
        return uint64(handle) * 1000 + uint64(uint160(account) % 1000);
    }

    fallback(bytes calldata data) external returns (bytes memory) {
        if (failNext) revert("core reverted");
        lastCall = data;
        return abi.encode(uint256(42));
    }
}

/// Exposes the internal MpcCore wrappers under test.
contract MpcCoreHarness {
    function transientInsertPermission(address user, uint256 nonce, bytes calldata signature) external {
        MpcCore.transientInsertPermission(user, nonce, signature);
    }

    function permitDelayed(uint256 handle, address account, uint32 confirmations) external {
        MpcCore.permit(gtUint256.wrap(handle), account, confirmations);
    }

    function releaseBlock(uint256 handle, address account) external view returns (uint64) {
        return MpcCore.releaseBlock(gtUint256.wrap(handle), account);
    }

    function verifyNote(uint256 key, uint128 y, uint256 qBurned, address user, bytes[] calldata signatures)
        external
        returns (uint256)
    {
        return gtUint256.unwrap(MpcCore.verifyNote(gtUint128.wrap(key), y, qBurned, user, signatures));
    }
}

/// Run with `forge test`. Pins the calldata each note-API wrapper sends (selector and argument order), so a drifted
/// signature in MpcInterface fails here instead of as a revert on a live chain.
contract MpcCoreNoteApiTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    MpcCoreHarness private harness;
    RecordingCore private acl;
    RecordingCore private verifier;

    /// Arbitrum Sepolia, whose core runs the note API. Foundry resets the chain id between tests, so set it each time.
    function setUp() external {
        vm.chainId(421614);
        bytes memory code = address(new RecordingCore()).code;
        vm.etch(BubbleAddresses.gcAcl(), code);
        vm.etch(BubbleAddresses.gcDecryptionVerifier(), code);
        acl = RecordingCore(BubbleAddresses.gcAcl());
        verifier = RecordingCore(BubbleAddresses.gcDecryptionVerifier());
        harness = new MpcCoreHarness();
    }

    function _eq(bytes memory a, bytes memory b, string memory what) private pure {
        require(keccak256(a) == keccak256(b), what);
    }

    function test_transientInsertPermission() external {
        bytes memory sig = hex"0102";
        harness.transientInsertPermission(address(0xA11CE), 7, sig);
        _eq(acl.lastCall(), abi.encodeWithSignature("transientInsertPermission(address,uint256,bytes)", address(0xA11CE), uint256(7), sig), "calldata");
    }

    function test_permitWithConfirmations() external {
        harness.permitDelayed(123, address(0xB0B), 20);
        _eq(
            acl.lastCall(),
            abi.encodeWithSignature("permit(uint256,address,uint32)", uint256(123), address(0xB0B), uint32(20)),
            "calldata"
        );
    }

    function test_releaseBlock() external {
        // 0xB0B == 2827, so 2827 % 1000 == 827
        require(harness.releaseBlock(123, address(0xB0B)) == 123_827, "handle and account passed through");
    }

    function test_verifyNote() external {
        bytes[] memory sigs = new bytes[](2);
        sigs[0] = hex"aa";
        sigs[1] = hex"bb";
        uint256 q = harness.verifyNote(5, 9, 77, address(0xA11CE), sigs);
        require(q == 77, "returns qBurned");
        _eq(
            verifier.lastCall(),
            abi.encodeWithSignature("verifyNote(uint256,uint128,uint256,address,bytes[])", uint256(5), uint128(9), uint256(77), address(0xA11CE), sigs),
            "calldata"
        );
    }

    /// A burn the verifier rejects must revert the caller, never return a quantity.
    function test_verifyNoteRevertsWhenTheVerifierDoes() external {
        verifier.setFailNext(true);
        vm.expectRevert(abi.encodeWithSignature("Error(string)", "core reverted"));
        harness.verifyNote(5, 9, 77, address(0xA11CE), new bytes[](0));
    }
}
