# @sodalabs/bubble-core-contracts

Solidity import package for Bubble app contracts.

App creators install this package and import the Solidity sources directly from `node_modules`. There is no copy step, sync script, generated address file, or JavaScript helper.

## Install

Install straight from the repository:

```bash
npm install github:soda-mpc/bubble-core-contracts
```

## Usage

Import the app-facing contracts directly:

```solidity
import "@sodalabs/bubble-core-contracts/contracts/bubble/MpcCore.sol";
import "@sodalabs/bubble-core-contracts/contracts/bubble/DecryptionCaller.sol";
```

Network-specific Bubble core addresses are selected inside the Solidity package by `block.chainid` through `contracts/bubble/BubbleAddresses.sol`. The same app contract source can be compiled and deployed to multiple supported networks without changing imports or package configuration.

## Supported Chains

`contracts/bubble/BubbleAddresses.sol` resolves addresses for:

| Network | Chain ID |
| --- | --- |
| Ethereum mainnet | `1` |
| Arbitrum One | `42161` |
| Polygon | `137` |
| Celo | `42220` |
| Sepolia | `11155111` |
| Arbitrum Sepolia | `421614` |
| Soda private Ethereum (internal) | `50505070` |

Unsupported chains revert with `UnsupportedBubbleChain(chainId)`.

Notes are spent with off-chain burns: `MpcCore.verifyNote` checks the evaluators' signatures over a burn. The
on-chain `oprfBurn` is gone, because the Bubble cores no longer run it; a contract that still calls it fails to
compile against this package instead of reverting after it has minted notes. Ethereum (`1`), Arbitrum One
(`42161`), Polygon (`137`), Sepolia (`11155111`) and the internal private Ethereum chain (`50505070`) still point
at an older core with neither `verifyNote`, `releaseBlock`, the transient insert grant nor `permit` with
confirmations, so the note API reverts there; use it only on Arbitrum Sepolia and Celo.

`forge test` runs two suites, with no dependencies:
- `test/BubbleAddresses.t.sol` checks the addresses every supported chain resolves to, and that other chains revert.
- `test/MpcCoreNoteApi.t.sol` pins the calldata of the note-API wrappers (`transientInsertPermission`, `permit` with
  confirmations, `releaseBlock`, `verifyNote`) against recording mocks, and that `verifyNote` reverts when the
  verifier does.

## Layout

- `contracts/bubble/BubbleAddresses.sol` - on-chain address registry keyed by `block.chainid`
- `contracts/bubble/MpcInterface.sol` - interfaces for deployed Bubble core contracts
- `contracts/bubble/MpcCore.sol` - app library for Bubble operations
- `contracts/bubble/DecryptionCaller.sol` - helper base contract for decryption callbacks

This package intentionally has no `main`, `exports`, or runtime JavaScript API. It is consumed through Solidity imports.

## Versioning

Bump `version` in `package.json` when you cut a release.

## License

Apache License 2.0. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).
