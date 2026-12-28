// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.26;

library BubbleAddresses {
    error UnsupportedBubbleChain(uint256 chainId);

    uint256 internal constant CHAIN_ETHEREUM = 1;
    uint256 internal constant CHAIN_SEPOLIA = 11155111;
    uint256 internal constant CHAIN_ARBITRUM = 42161;
    uint256 internal constant CHAIN_ARBITRUM_SEPOLIA = 421614;
    uint256 internal constant CHAIN_POLYGON = 137;
    uint256 internal constant CHAIN_PRIVATE_ETHEREUM = 50505070;
    uint256 internal constant CHAIN_CELO = 42220;
    uint256 internal constant CHAIN_AVALANCHE = 43114;
    uint256 internal constant CHAIN_ROBINHOOD = 4663;
    uint256 internal constant CHAIN_XDC = 50;

    function gcAcl() internal view returns (address) {
        uint256 chainId = block.chainid;

        if (chainId == CHAIN_ETHEREUM) return 0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6;
        if (chainId == CHAIN_ARBITRUM) return 0xb245bfe0e8D4675cC16dd081B8b2A56Dd55332f1;
        if (chainId == CHAIN_SEPOLIA) return 0x042bb9e9F4b6503D63E6b56b39114A634cd60a6b;
        if (chainId == CHAIN_PRIVATE_ETHEREUM) return 0xDaA920259d039410b537959c7E920f58AF8877AD;
        if (chainId == CHAIN_ARBITRUM_SEPOLIA) return 0x151D20043d86d406428bAc0021a74CB00eDD0166;
        if (chainId == CHAIN_POLYGON) return 0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6;
        if (chainId == CHAIN_CELO) return 0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6;
        if (chainId == CHAIN_AVALANCHE) return 0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6;
        if (chainId == CHAIN_ROBINHOOD) return 0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6;
        if (chainId == CHAIN_XDC) return 0x6d367E9D7e160a38dd593D1D41Eb3c9D4f8930a6;
        revert UnsupportedBubbleChain(chainId);
    }

    function gcHandler() internal view returns (address) {
        uint256 chainId = block.chainid;

        if (chainId == CHAIN_ETHEREUM) return 0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960;
        if (chainId == CHAIN_ARBITRUM) return 0xa2730c7F4a134AF53dEeEa817E94491f08332831;
        if (chainId == CHAIN_SEPOLIA) return 0xC2Aa72578ae69092D60C9Cd8e2DFC8D5FEE3dF15;
        if (chainId == CHAIN_PRIVATE_ETHEREUM) return 0xB7D075b6B72DDdc0bFeC42c4dC3bB669dA4BbBEF;
        if (chainId == CHAIN_ARBITRUM_SEPOLIA) return 0xaf4be7A9B141c017f0C0A8226e4417392d4a50CE;
        if (chainId == CHAIN_POLYGON) return 0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960;
        if (chainId == CHAIN_CELO) return 0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960;
        if (chainId == CHAIN_AVALANCHE) return 0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960;
        if (chainId == CHAIN_ROBINHOOD) return 0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960;
        if (chainId == CHAIN_XDC) return 0x5a86e46958A1DB4eb00c19B7CE0FD7ea3801c960;
        revert UnsupportedBubbleChain(chainId);
    }

    function gcDecryptionVerifier() internal view returns (address) {
        uint256 chainId = block.chainid;

        if (chainId == CHAIN_ETHEREUM) return 0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E;
        if (chainId == CHAIN_ARBITRUM) return 0x6CaB774Fb862eC36F5793d1f20266ca7B52ad79A;
        if (chainId == CHAIN_SEPOLIA) return 0x61C0D5211F85Db7367fb18bB3D0D94a0f6b8E578;
        if (chainId == CHAIN_PRIVATE_ETHEREUM) return 0xec8176d47bF788d71215ed4C33fD26Dc89B9121A;
        if (chainId == CHAIN_ARBITRUM_SEPOLIA) return 0x7cF497aAb98C3f37300169187FA43C7fD5584Ff0;
        if (chainId == CHAIN_POLYGON) return 0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E;
        if (chainId == CHAIN_CELO) return 0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E;
        if (chainId == CHAIN_AVALANCHE) return 0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E;
        if (chainId == CHAIN_ROBINHOOD) return 0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E;
        if (chainId == CHAIN_XDC) return 0xfAF57a0BD933ac1a30f156a712bfE52e4436ea8E;

        revert UnsupportedBubbleChain(chainId);
    }
}
