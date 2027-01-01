// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.26;

import {BubbleAddresses} from "../contracts/bubble/BubbleAddresses.sol";

/// The Foundry cheatcodes this test uses, so it needs no forge-std dependency.
interface Vm {
    function chainId(uint256 newChainId) external;
    function expectRevert(bytes calldata revertData) external;
    function readFile(string calldata path) external view returns (string memory);
    function parseJsonKeys(string calldata json, string calldata key) external pure returns (string[] memory);
    function parseJsonAddress(string calldata json, string calldata key) external pure returns (address);
    function parseUint(string calldata stringifiedValue) external pure returns (uint256);
    function toString(uint256 value) external pure returns (string memory);
}

/// Exposes the internal library getters so a test can call them and expect reverts.
contract BubbleAddressesHarness {
    function all() external view returns (address acl, address handler, address verifier) {
        return (BubbleAddresses.gcAcl(), BubbleAddresses.gcHandler(), BubbleAddresses.gcDecryptionVerifier());
    }

    function gcAcl() external view returns (address) {
        return BubbleAddresses.gcAcl();
    }

    function gcHandler() external view returns (address) {
        return BubbleAddresses.gcHandler();
    }

    function gcDecryptionVerifier() external view returns (address) {
        return BubbleAddresses.gcDecryptionVerifier();
    }
}

/// Run with `forge test`. Pins the addresses of every chain the library supports, so a typo or a swapped getter
/// fails here instead of at runtime on that chain.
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

    /// Each getter on its own, so a missing revert in any one of them fails.
    function _assertUnsupported(uint256 chainId) private {
        vm.chainId(chainId);
        bytes memory err = abi.encodeWithSelector(BubbleAddresses.UnsupportedBubbleChain.selector, chainId);
        vm.expectRevert(err);
        harness.gcAcl();
        vm.expectRevert(err);
        harness.gcHandler();
        vm.expectRevert(err);
        harness.gcDecryptionVerifier();
    }

    function _supportedChainIds() private pure returns (uint256[] memory ids) {
        ids = new uint256[](10);
        ids[0] = BubbleAddresses.CHAIN_ETHEREUM;
        ids[1] = BubbleAddresses.CHAIN_SEPOLIA;
        ids[2] = BubbleAddresses.CHAIN_ARBITRUM;
        ids[3] = BubbleAddresses.CHAIN_ARBITRUM_SEPOLIA;
        ids[4] = BubbleAddresses.CHAIN_POLYGON;
        ids[5] = BubbleAddresses.CHAIN_PRIVATE_ETHEREUM;
        ids[6] = BubbleAddresses.CHAIN_CELO;
        ids[7] = BubbleAddresses.CHAIN_AVALANCHE;
        ids[8] = BubbleAddresses.CHAIN_ROBINHOOD;
        ids[9] = BubbleAddresses.CHAIN_XDC;
    }

    /// Verifies that contracts/bubble/addresses.json and BubbleAddresses.sol agree on every chain and address,
    /// with no missing or extra entries.
    function test_addressesJsonMatchesLibrary() external {
        string memory json = vm.readFile("./contracts/bubble/addresses.json");
        string[] memory keys = vm.parseJsonKeys(json, "$");
        uint256[] memory expectedIds = _supportedChainIds();

        require(keys.length == expectedIds.length, "chain count mismatch");

        for (uint256 i = 0; i < keys.length; i++) {
            uint256 cid = vm.parseUint(keys[i]);
            string memory prefix = string.concat("$.", keys[i]);
            string[] memory fieldKeys = vm.parseJsonKeys(json, prefix);
            require(fieldKeys.length == 3, "unexpected field count");

            address jsonAcl = vm.parseJsonAddress(json, string.concat(prefix, ".gcAcl"));
            address jsonHandler = vm.parseJsonAddress(json, string.concat(prefix, ".gcHandler"));
            address jsonVerifier = vm.parseJsonAddress(json, string.concat(prefix, ".gcDecryptionVerifier"));

            require(jsonAcl != address(0) && jsonHandler != address(0) && jsonVerifier != address(0), "zero address");
            require(jsonAcl != jsonHandler && jsonAcl != jsonVerifier && jsonHandler != jsonVerifier, "duplicate address");

            _assertChain(cid, jsonAcl, jsonHandler, jsonVerifier);
        }

        // Also assert every CHAIN_* constant is present as a key in the JSON map.
        for (uint256 i = 0; i < expectedIds.length; i++) {
            string memory expectedKey = vm.toString(expectedIds[i]);
            bool found = false;
            for (uint256 j = 0; j < keys.length; j++) {
                if (keccak256(bytes(keys[j])) == keccak256(bytes(expectedKey))) {
                    found = true;
                    break;
                }
            }
            require(found, "missing chain in addresses.json");
        }
    }

    function test_celoMainnet() external {
        _assertChain(
            42220,
            0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6,
            0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960,
            0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E
        );
    }

    function test_avalancheMainnet() external {
        _assertChain(
            43114,
            0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6,
            0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960,
            0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E
        );
    }

    function test_robinhoodMainnet() external {
        _assertChain(
            4663,
            0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6,
            0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960,
            0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E
        );
    }

    function test_xdcMainnet() external {
        _assertChain(
            50,
            0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6,
            0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960,
            0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E
        );
    }

    function test_arbitrumSepolia() external {
        _assertChain(
            421614,
            0x151D20043d86d406428bAc0021a74CB00eDD0166,
            0xaf4be7A9B141c017f0C0A8226e4417392d4a50CE,
            0x7cF497aAb98C3f37300169187FA43C7fD5584Ff0
        );
    }

    function test_ethereumMainnet() external {
        _assertChain(
            1,
            0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6,
            0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960,
            0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E
        );
    }

    function test_arbitrumOne() external {
        _assertChain(
            42161,
            0xb245bfe0e8D4675cC16dd081B8b2A56Dd55332f1,
            0xa2730c7F4a134AF53dEeEa817E94491f08332831,
            0x6CaB774Fb862eC36F5793d1f20266ca7B52ad79A
        );
    }

    function test_polygon() external {
        _assertChain(
            137,
            0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6,
            0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960,
            0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E
        );
    }

    function test_sepolia() external {
        _assertChain(
            11155111,
            0x042bb9e9F4b6503D63E6b56b39114A634cd60a6b,
            0xC2Aa72578ae69092D60C9Cd8e2DFC8D5FEE3dF15,
            0x61C0D5211F85Db7367fb18bB3D0D94a0f6b8E578
        );
    }

    function test_privateEthereum() external {
        _assertChain(
            50505070,
            0xDaA920259d039410b537959c7E920f58AF8877AD,
            0xB7D075b6B72DDdc0bFeC42c4dC3bB669dA4BbBEF,
            0xec8176d47bF788d71215ed4C33fD26Dc89B9121A
        );
    }

    function test_celoTestnetsUnsupported() external {
        _assertUnsupported(44787); // Alfajores
        _assertUnsupported(11142220); // Celo Sepolia
    }

    function test_avalancheFujiUnsupported() external {
        _assertUnsupported(43113); // Fuji
    }

    function test_robinhoodTestnetUnsupported() external {
        _assertUnsupported(46630);
    }

    function test_xdcApothemUnsupported() external {
        _assertUnsupported(51);
    }
}
