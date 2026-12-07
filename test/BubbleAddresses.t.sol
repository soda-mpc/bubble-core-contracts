// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.26;

import {BubbleAddresses} from "../contracts/bubble/BubbleAddresses.sol";

/// The Foundry cheatcodes this test uses, so it needs no forge-std dependency.
interface Vm {
    function chainId(uint256 newChainId) external;
    function expectRevert(bytes calldata revertData) external;
}

/// Exposes the internal library getters so a test can call them and expect reverts.
contract BubbleAddressesHarness {
    function all() external view returns (address acl, address handler, address verifier) {
        return (BubbleAddresses.gcAcl(), BubbleAddresses.gcHandler(), BubbleAddresses.gcDecryptionVerifier());
    }
}

/// Run with `forge test`. Pins each chain's addresses, so a typo or a swapped getter fails here instead of at
/// runtime on that chain.
contract BubbleAddressesTest {
    Vm private constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    BubbleAddressesHarness private harness = new BubbleAddressesHarness();

    function _assertChain(uint256 chainId, address acl, address handler, address verifier) private {
        vm.chainId(chainId);
        (address a, address h, address v) = harness.all();
        require(a == acl, "gcAcl");
        require(h == handler, "gcHandler");
        require(v == verifier, "gcDecryptionVerifier");
    }

    function _assertUnsupported(uint256 chainId) private {
        vm.chainId(chainId);
        vm.expectRevert(abi.encodeWithSelector(BubbleAddresses.UnsupportedBubbleChain.selector, chainId));
        harness.all();
    }

    function test_celoMainnet() external {
        _assertChain(
            42220,
            0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6,
            0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960,
            0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E
        );
    }

    function test_arbitrumSepoliaUnchanged() external {
        _assertChain(
            421614,
            0x151D20043d86d406428bAc0021a74CB00eDD0166,
            0xaf4be7A9B141c017f0C0A8226e4417392d4a50CE,
            0x7cF497aAb98C3f37300169187FA43C7fD5584Ff0
        );
    }

    function test_celoTestnetsUnsupported() external {
        _assertUnsupported(44787); // Alfajores
        _assertUnsupported(11142220); // Celo Sepolia
    }
}
