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
| Avalanche C-Chain | `43114` |
| Robinhood Chain | `4663` |
| XDC Network | `50` |
| Sepolia | `11155111` |
| Arbitrum Sepolia | `421614` |
| Soda private Ethereum (internal) | `50505070` |

Unsupported chains revert with `UnsupportedBubbleChain(chainId)`.

Notes are spent with off-chain burns: `MpcCore.verifyNote` checks the evaluators' signatures over a burn. The
on-chain `oprfBurn` is removed from this package, because the current Bubble cores no longer have it; a contract
that still calls it fails to compile instead of reverting after it has minted notes.

The internal private Ethereum chain (`50505070`) still points at an older core. It still has `OprfMint` and
`OprfBurn`, but none of `verifyNote`, `releaseBlock`, the transient insert grant or `permit` with confirmations.
There the note API reverts, and **do not call `oprfMint`**: it succeeds, but this package has no way to spend the
notes it mints.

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

### 0.1.2

- Adds XDC Network (`50`), which has the same addresses as Ethereum, Polygon, Celo, Avalanche C-Chain and Robinhood
  Chain. Addresses on the other chains are unchanged.

### 0.1.1

- Adds Robinhood Chain (`4663`), which has the same addresses as Ethereum, Polygon, Celo and Avalanche C-Chain.
  Addresses on the other chains are unchanged.

### 0.1.0

- The final Bubble deployments. Compared with `0.0.1`, Ethereum, Polygon, Arbitrum One, Sepolia and Arbitrum Sepolia
  have a new GCACL, GCHandler and decryption verifier, and Celo and Avalanche C-Chain are new. Only the internal
  private Ethereum chain (`50505070`) keeps its addresses.
- The note API (`verifyNote`, `permit` with confirmations, `releaseBlock`, the transient insert grant) replaces
  `oprfBurn`, which is removed.

The addresses are compiled into every contract that uses this package. A contract deployed against `0.0.1` (or an earlier commit of this repository) keeps
calling the previous Bubble deployment on its chain, and the new deployment does not know the handles or permits it
created there. So do not upgrade such a proxy to an implementation built against `0.1.0`: deploy a new contract.

## License

Apache License 2.0. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).
