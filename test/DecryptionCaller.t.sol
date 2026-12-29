// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.26;

import "../contracts/bubble/DecryptionCaller.sol";
import {RecordingCore, Vm} from "./MpcCoreNoteApi.t.sol";

/// Stands in for the verifier: accepts every result, or none.
contract VerifierStub {
    bool public refuse;

    function setRefuse(bool refuse_) external {
        refuse = refuse_;
    }

    function verifyDecryptionSignatures(uint256[] memory, bytes[] memory, bytes[] memory) external view returns (bool) {
        return !refuse;
    }
}

/// An app that asks for a pull-only decryption and takes the result with or without clearing its handles.
contract PullOnlyApp is DecryptionCaller {
    uint256 public settled;

    function request(uint256 handle) external returns (uint256) {
        uint256[] memory handles = new uint256[](1);
        handles[0] = handle;
        return requestDecryption(handles, PULL_ONLY_CALLBACK_SELECTOR);
    }

    function settle(uint256 id, bytes[] memory outputs, bytes[] memory signatures)
        external
        verifyCallback(id, outputs, signatures)
    {
        settled++;
    }

    function settleOnce(uint256 id, bytes[] memory outputs, bytes[] memory signatures)
        external
        verifyCallback(id, outputs, signatures)
    {
        clearDecryptHandles(id);
        settled++;
    }
}

/// Run with `forge test`.
contract DecryptionCallerTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    PullOnlyApp private app;

    function setUp() external {
        vm.chainId(421614);
        vm.etch(BubbleAddresses.gcHandler(), address(new RecordingCore()).code);
        vm.etch(BubbleAddresses.gcDecryptionVerifier(), address(new VerifierStub()).code);
        app = new PullOnlyApp();
    }

    /// The core reserves this selector: any other value would have the relayer push the result.
    function test_requestsWithTheReservedSelector() external {
        uint256 id = app.request(7);
        uint256[] memory handles = new uint256[](1);
        handles[0] = 7;
        require(
            keccak256(RecordingCore(BubbleAddresses.gcHandler()).lastCall())
                == keccak256(abi.encodeWithSignature("RequestDecryption(uint256,uint256[],bytes4)", id, handles, bytes4(0xffffffff))),
            "calldata"
        );
    }

    /// verifyCallback keeps the handles, so clearing them is up to the app.
    function test_aResultVerifiesAgainUntilItsHandlesAreCleared() external {
        uint256 id = app.request(7);
        app.settle(id, new bytes[](1), new bytes[](0));
        app.settle(id, new bytes[](1), new bytes[](0));
        app.settleOnce(id, new bytes[](1), new bytes[](0));
        vm.expectRevert(abi.encodeWithSelector(DecryptionCaller.DecryptionIDDoesNotExist.selector, id));
        app.settleOnce(id, new bytes[](1), new bytes[](0));
        require(app.settled() == 3, "settled three times");
    }

    function test_refusesAResultTheVerifierRefuses() external {
        uint256 id = app.request(7);
        VerifierStub(BubbleAddresses.gcDecryptionVerifier()).setRefuse(true);
        vm.expectRevert(abi.encodeWithSelector(DecryptionCaller.InvalidSignatures.selector, id));
        app.settle(id, new bytes[](1), new bytes[](0));
    }
}
