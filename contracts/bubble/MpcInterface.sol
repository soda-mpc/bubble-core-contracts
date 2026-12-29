// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.26;

// Callback selector reserved for pull-only decryption requests.
// Pass it to `RequestDecryption` to have the result decrypted and signed but never pushed: the relayer
// sends no callback. Anyone fetches the signed result from the user interactor's GetDecryption (the
// tx data is `abi.encode(decryptID, outputs, signatures)`, with no selector in front) and submits it to
// the contract, which verifies it with GCDecryptionVerifier. Use it when the contract must act on the
// result in the same transaction as its settlement. A function whose selector equals this value is
// never called back. The zero selector is not a pull-only request: `RequestDecryption` reverts on it
// with `MissingCallbackSelector`, so a contract that did not set its callback finds out at once.
// The signed result stays fetchable and anyone can submit it again, so the function that receives it
// must verify it against the handles it stored for the request (DecryptionCaller.verifyCallback) and
// clear them (DecryptionCaller.clearDecryptHandles) before acting on the value.
bytes4 constant PULL_ONLY_CALLBACK_SELECTOR = 0xffffffff;

interface GCExtendedOperations {

    function SetPublic(bytes1 metaData, uint256 ct) external returns (uint256 result);
    function Rand(bytes1 metaData) external returns (uint256 result);
    function RandBoundedBits(bytes1 metaData, uint8 numBits) external returns (uint256 result);
    function Add(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function CheckedAdd(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 overflowBit, uint256 result);
    function Sub(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function CheckedSub(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 overflowBit, uint256 result);
    function Mul(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function CheckedMul(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 overflowBit, uint256 result);
    function Div(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Rem(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function And(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Or(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Xor(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Shl(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Shr(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Eq(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Ne(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Ge(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Gt(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Le(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Lt(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Min(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Max(bytes3 metaData, uint256 lhs, uint256 rhs) external returns (uint256 result);
    function Mux(bytes3 metaData, uint256 bit, uint256 a,uint256 b) external returns (uint256 result);
    function Not(bytes1 metaData, uint256 a) external returns (uint256 result);
    function Transfer(bytes4 metaData, uint256 from, uint256 to, uint256 amount) external returns (uint256 new_from, uint256 new_to, uint256 res);
    function TransferWithAllowance(bytes5 metaData, uint256 from, uint256 to, uint256 amount, uint256 allowance) external returns (uint256 new_from, uint256 new_to, uint256 res, uint256 new_allowance);
    function ValidateCiphertext(bytes1 metaData, address userAddress, uint256 ciphertext) external returns (uint256 result);
    function ValidateCiphertext(bytes1 metaData, address userAddress, uint256 ciphertextHigh, uint256 ciphertextLow) external returns (uint256 result);
    // callbackSelector is PULL_ONLY_CALLBACK_SELECTOR for a pull-only request.
    function RequestDecryption(uint256 decryptID, uint256[] calldata handles, bytes4 callbackSelector) external;
    function OprfMint(uint256 key, uint256 q) external returns (uint256 x, uint256 y);
    function getHandleVersion() external pure returns (uint8 major, uint8 minor, uint8 patch);
}

interface GCVerifier {
    function verifyDecryptionSignatures(
        uint256[] memory handlesList,
        bytes[] memory decryptedResult,
        bytes[] memory signatures
    ) external returns (bool);
    
    function verifyNote(uint256 keyHandle, uint128 y, uint256 qBurned, address user, bytes[] calldata signatures) external;

    function verifyInput(uint256 handle, address user, bytes[] calldata signatures) external;
}

/// @notice What a token whose notes are burned off-chain exposes. Bubble reads the key from the token a burn
///         names, so which key a note is burned under is the token's choice, never the requester's; the token
///         must be permitted on the handle it returns.
interface NoteToken {
    /// @notice Handle of the OPRF key the token's notes are minted under.
    function tokenKeyHandle() external view returns (uint256);
}

interface GCACL {

    function permit(uint256 handle, address account) external;
    function permit(uint256 handle, address account, uint32 confirmations) external;
    function permitTransient(uint256 handle, address account) external;
    function isPermitted(uint256 handle, address account) external view returns (bool);
    function isPermittedTransient(uint256 handle, address account) external view returns (bool);
    function isPermittedPersistent(uint256 handle, address account) external view returns (bool);
    function releaseBlock(uint256 handle, address account) external view returns (uint64);

    /// View permissions
    function permitFullViewAccess(address permittee, uint64 expirationDate) external;
    function permitContractViewAccess(address permittee, address contractAddress, uint64 expirationDate) external;
    function revokeFullViewPermission(address permittee) external;
    function revokeContractViewPermission(address permittee, address contractAddress) external;
    function isFullViewPermitted(address permitter, address permittee) external view returns (bool);
    function isContractViewPermitted(address permitter, address permittee, address contractAddress) external view returns (bool);
    function isPermittedToView(address permitter, address permittee, uint256 handle) external view returns (bool);

    /// Insert permissions
    function permitFullInsertAccess(address permittee, uint64 expirationDate) external;
    function permitContractInsertAccess(address permittee, address contractAddress, uint64 expirationDate) external;
    function revokeFullInsertPermission(address permittee) external;
    function revokeContractInsertPermission(address permittee, address contractAddress) external;
    function isFullInsertPermitted(address permitter, address permittee) external view returns (bool);
    function isContractInsertPermitted(address permitter, address permittee, address contractAddress) external view returns (bool);

    /// Transient insert grant (user-signed, valid for one transaction)
    function transientInsertPermission(address user, uint256 nonce, bytes calldata signature) external;
    function isTransientInsertPermitted(address user, address contractAddress) external view returns (bool);
    function isInsertPermitted(address permitter, address permittee) external view returns (bool);
    function transientInsertNonce(address user) external view returns (uint256);
    function transientInsertPermissionDigest(address user, uint256 nonce, address contractAddress) external view returns (bytes32);
}
