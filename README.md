# @sodalabs/bubble-core-contracts

**Smart privacy for smart contracts: privacy on YOUR terms.**

Solidity import package for **Bubble** by **Soda Labs**. It contains `MpcCore.sol` (encrypted data types and MPC operations), `MpcInterface.sol` (interfaces), `BubbleAddresses.sol` (chain-aware address lookup), and `DecryptionCaller.sol` (decryption callbacks), which developers use to build **encrypted smart contracts** on public EVM chains.

Garbled circuits provide **one-time FHE** and are a **building block used in zero-knowledge (ZK) constructions**. Powered by **garbled-circuit multi-party computation (GC-MPC)** using standard **AES**, Bubble runs in production, live across **7 EVM mainnets** (Ethereum, Arbitrum One, Polygon, Avalanche C-Chain, Celo, Robinhood Chain, and XDC Network) with **ERC-7984** confidential tokens, with exact 1:1 wrapping of supported tokens on each chain.

- **Docs:** [docs.sodalabs.xyz](https://docs.sodalabs.xyz) | **Website:** [sodalabs.xyz](https://www.sodalabs.xyz/?utm_source=github&utm_medium=readme&utm_campaign=ai-visibility) | **ERC-7984:** [sodalabs.xyz/erc-7984](https://www.sodalabs.xyz/erc-7984?utm_source=github&utm_medium=readme&utm_campaign=ai-visibility) | **Token Contracts:** [soda-mpc/confidential-tokens](https://github.com/soda-mpc/confidential-tokens)

App creators install this package and import the Solidity sources directly from `node_modules`. There is no copy step, sync script, generated address file, or JavaScript helper.

## Install

Install from npm:

```bash
npm install @sodalabs/bubble-core-contracts@0.2.0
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

`verifyNote` proves the burn, not who submits it: the evaluators sign the calling contract, the key, `y`, the burned
quantity and `user`, not the transaction sender. Anyone who sees a signed burn in the mempool can submit it first,
through any entrypoint of the contract. So credit the burned quantity to `user` only, never to `msg.sender` or to a
recipient the caller passes in, and expect the honest transaction to revert once a front-run has spent the note.

`MpcCore.verifyInput` takes a value Bubble validated off-chain, for the account that calls your contract. That account
can be a smart account. It names `msg.sender` as the account. A contract that takes gasless calls through an ERC-2771
forwarder uses `MpcCore.verifyInputForAccount(handle, _msgSender(), signatures)` instead, because there `msg.sender` is
the forwarder:
- The account must be the caller the contract authenticated, never an address passed in as an argument. Signatures are
  public once used, so anyone could then present another account's input.
- Validate the input for the user, never for the forwarder: `MpcCore.verifyInput` would take an input validated for the
  forwarder from anyone who uses it.
- Signatures are not used up: the same input verifies again in a later call by the same account.

A decryption requested with `PULL_ONLY_CALLBACK_SELECTOR` is never pushed: anyone fetches the signed result and submits
it, as often as they like. `DecryptionCaller.verifyCallback` keeps the handles, so a function that must run once per
request calls `clearDecryptHandles(decryptID)` before it acts on the value.

The internal private Ethereum chain (`50505070`) still points at an older core. It still has `OprfMint` and
`OprfBurn`, but none of `verifyNote`, `verifyInput`, `releaseBlock`, the transient insert grant or `permit` with
confirmations, and it predates pull-only decryption requests. There the note API reverts, and **do not call
`oprfMint`**: it succeeds, but this package has no way to spend the notes it mints.

`forge test` runs four suites, with no dependencies:
- `test/BubbleAddresses.t.sol` checks the addresses every supported chain resolves to, and that other chains revert.
- `test/MpcCoreNoteApi.t.sol` pins the calldata of the note-API wrappers (`transientInsertPermission`, `permit` with
  confirmations, `verifyNote`) against recording mocks, and that `verifyNote` reverts when the verifier does.
- `test/MpcCoreVerifyInput.t.sol` pins the calldata of `verifyInput` and `verifyInputForAccount`, the account each
  names, and that each overload refuses a handle of another type.
- `test/DecryptionCaller.t.sol` pins the pull-only selector, and that a result verifies again until its handles are
  cleared.

## Layout

- `contracts/bubble/BubbleAddresses.sol` - on-chain address registry keyed by `block.chainid`
- `contracts/bubble/MpcInterface.sol` - interfaces for deployed Bubble core contracts
- `contracts/bubble/MpcCore.sol` - app library for Bubble operations
- `contracts/bubble/DecryptionCaller.sol` - helper base contract for decryption callbacks

This package intentionally has no `main`, `exports`, or runtime JavaScript API. It is consumed through Solidity imports.

## Versioning

Bump `version` in `package.json`, and the version in the install command above, when you cut a release.

### 0.2.0

Matches the Bubble core v2.2.0, plus `MpcCore.verifyInputForAccount`, which needs nothing new from the core. Addresses
are unchanged on every chain.

- Adds `MpcCore.verifyInput` and `MpcCore.verifyInputForAccount` for every type, `PULL_ONLY_CALLBACK_SELECTOR`,
  `DecryptionCaller.clearDecryptHandles`, and `verifyInput` and `getHandleVersion` in the interfaces.
- **Breaking:** the interface `GCDecryptionVerifier` is now `GCVerifier`. `BubbleAddresses.gcDecryptionVerifier()` keeps
  its name.
- **Breaking:** the `MpcCore.releaseBlock` wrappers are removed. Call
  `GCACL(BubbleAddresses.gcAcl()).releaseBlock(handle, account)` instead.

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
