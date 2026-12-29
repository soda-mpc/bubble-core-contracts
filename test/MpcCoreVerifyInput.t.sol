// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.26;

import "../contracts/bubble/MpcCore.sol";
import {BubbleAddresses} from "../contracts/bubble/BubbleAddresses.sol";
import {RecordingCore, Vm} from "./MpcCoreNoteApi.t.sol";

/// Exposes the internal verifyInput overloads under test.
contract VerifyInputHarness {
    /// Takes `handle` as a value of type `t`.
    function verifyInput(MpcCore.MPC_TYPE t, uint256 handle, bytes[] calldata signatures) external returns (uint256) {
        if (t == MpcCore.MPC_TYPE.SBOOL_T) return gtBool.unwrap(MpcCore.verifyInput(gtBool.wrap(handle), signatures));
        if (t == MpcCore.MPC_TYPE.SUINT8_T) return gtUint8.unwrap(MpcCore.verifyInput(gtUint8.wrap(handle), signatures));
        if (t == MpcCore.MPC_TYPE.SUINT16_T) return gtUint16.unwrap(MpcCore.verifyInput(gtUint16.wrap(handle), signatures));
        if (t == MpcCore.MPC_TYPE.SUINT32_T) return gtUint32.unwrap(MpcCore.verifyInput(gtUint32.wrap(handle), signatures));
        if (t == MpcCore.MPC_TYPE.SUINT64_T) return gtUint64.unwrap(MpcCore.verifyInput(gtUint64.wrap(handle), signatures));
        if (t == MpcCore.MPC_TYPE.SUINT128_T) return gtUint128.unwrap(MpcCore.verifyInput(gtUint128.wrap(handle), signatures));
        if (t == MpcCore.MPC_TYPE.SUINT256_T) return gtUint256.unwrap(MpcCore.verifyInput(gtUint256.wrap(handle), signatures));
        revert("no overload");
    }
}

/// Run with `forge test`. Pins the calldata `verifyInput` sends and the handle type each overload accepts.
contract MpcCoreVerifyInputTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    VerifyInputHarness private harness;
    RecordingCore private verifier;

    function setUp() external {
        vm.chainId(421614);
        vm.etch(BubbleAddresses.gcDecryptionVerifier(), address(new RecordingCore()).code);
        verifier = RecordingCore(BubbleAddresses.gcDecryptionVerifier());
        harness = new VerifyInputHarness();
    }

    function _types() private pure returns (MpcCore.MPC_TYPE[7] memory) {
        return [
            MpcCore.MPC_TYPE.SBOOL_T,
            MpcCore.MPC_TYPE.SUINT8_T,
            MpcCore.MPC_TYPE.SUINT16_T,
            MpcCore.MPC_TYPE.SUINT32_T,
            MpcCore.MPC_TYPE.SUINT64_T,
            MpcCore.MPC_TYPE.SUINT128_T,
            MpcCore.MPC_TYPE.SUINT256_T
        ];
    }

    /// The type sits above the three version bytes; the bits around it are set, so only the right ones may be read.
    function _handle(MpcCore.MPC_TYPE t) private pure returns (uint256) {
        return (uint256(0xABCDEF) << 32) | (uint256(t) << 24) | 0xFFFFFF;
    }

    function test_eachTypeReachesTheVerifierForTheCaller() external {
        bytes[] memory sigs = new bytes[](2);
        sigs[0] = hex"aa";
        sigs[1] = hex"bb";
        MpcCore.MPC_TYPE[7] memory types = _types();
        for (uint256 i = 0; i < types.length; i++) {
            uint256 handle = _handle(types[i]);
            require(harness.verifyInput(types[i], handle, sigs) == handle, "returns the handle");
            require(
                keccak256(verifier.lastCall())
                    == keccak256(abi.encodeWithSignature("verifyInput(uint256,address,bytes[])", handle, address(this), sigs)),
                "calldata"
            );
        }
    }

    function test_refusesAHandleOfAnotherType() external {
        MpcCore.MPC_TYPE[7] memory types = _types();
        for (uint256 i = 0; i < types.length; i++) {
            for (uint256 j = 0; j < types.length; j++) {
                if (i == j) continue;
                uint256 handle = _handle(types[j]);
                vm.expectRevert(abi.encodeWithSelector(MpcCore.InputTypeMismatch.selector, handle, types[i]));
                harness.verifyInput(types[i], handle, new bytes[](0));
            }
        }
    }

    /// An input the verifier rejects must revert the caller, never return a handle.
    function test_revertsWhenTheVerifierDoes() external {
        verifier.setFailNext(true);
        vm.expectRevert(abi.encodeWithSignature("Error(string)", "core reverted"));
        harness.verifyInput(MpcCore.MPC_TYPE.SUINT256_T, _handle(MpcCore.MPC_TYPE.SUINT256_T), new bytes[](0));
    }
}
