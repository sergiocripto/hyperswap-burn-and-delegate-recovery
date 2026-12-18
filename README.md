# Accidental `burnV3` on HyperSwap's DelegatedPositionVault — recovery request

> ## ✅ RESOLVED — 2026-12-18
>
> The HyperSwap team returned position `#193999` to its owner on
> **2026-12-18 at 11:59 UTC**, in
> [`0x8b535432…3a0128a2`](https://hyperevmscan.io/tx/0x8b535432b56e285d2b547344ac3fdb464d7b51d37ff148906a0706df3a0128a2)
> — the fourth `pause()` → `emergencyWithdrawERC721()` → `unpause()` recovery
> this vault has seen.
>
> The position came back **fully intact**: liquidity `585,279,903,536,871`,
> identical to what went in, same tick range, nothing skimmed.
>
> **Thank you to the HyperSwap team, and to the Hyperliquid moderator who
> relayed the request when no other channel was reachable.**
>
> This repository stays up, unchanged below, as a reference for the next person
> who clicks that button. If that's you: the summary is that the principal is
> *not* recoverable by you, only the team can return it, and the sections below
> show exactly how to document your case.

A factual, fully verifiable record of a user-error interaction with HyperSwap's
`DelegatedPositionVault`, and a request for the same administrative recovery the
HyperSwap team had already performed three times before this one.

**This was never a bug report and never an accusation.** The contract behaved
exactly as documented. The mistake was the user's. This repository exists
because at the time there was no working support channel to reach the team
through.

---

## Summary

| | |
|---|---|
| Date | 2026-12-10, 15:37 UTC (block 53,537,609) |
| Wallet | `0x9bA1093FFab5C6DFa608C3940e1eCdE2a7b65990` |
| Transaction | [`0x75cb0183…49f6f6e`](https://hyperevmscan.io/tx/0x75cb0183b9196daa6099530406d7a7e3809ae6e6c7815c15950cb894149f6f6e) |
| Function called | `burnV3(193999, 0x9bA1093F…b65990)` — selector `0x10ce62f0` |
| Vault | [`0x744C89B7b7F8Cb1E955B1Dcd842A5378d75c96Dc`](https://hyperevmscan.io/address/0x744C89B7b7F8Cb1E955B1Dcd842A5378d75c96Dc) — *Delegated Position Vault Hyperswap* (`DPV-HS`) |
| Position locked | V3 NFT `#193999` — WHYPE/UBTC, 0.01% fee |
| Position contents | ~74.74 WHYPE + 0.1000 UBTC (liquidity 585,279,903,536,871; ticks −297,577 / −295,663) |
| Receipt held | `DPV-HS #280`, still in the wallet, untouched |

The user believed "Burn and Delegate" was a staking action. It is not: it locks
the liquidity permanently and returns only the right to collect fees.

## Why the principal cannot be recovered by the user

Verified by disassembling the vault's runtime bytecode and cross-checked against
the team's own published ABI ([`DelegatedPositionVault.json`](https://github.com/HyperSwap-Labs/how-tos-burn-and-earn-v3/blob/main/src/abi/DelegatedPositionVault.json),
mirrored in [`evidence/`](evidence/DelegatedPositionVault.abi.json)):

- The vault exposes **31 functions**. None of them lets a user withdraw a
  deposited position. There is no `withdraw`, `unlock`, `unstake` or equivalent.
- The selector for `decreaseLiquidity` (`0x0c49ccbe`) **does not appear anywhere
  in the runtime bytecode**. The vault is structurally incapable of asking the
  position manager to release liquidity. The only outbound position call is
  `collect` — fees only.

This is by design and is clearly stated in the team's own README: *"locking
liquidity permanently"*. No complaint is being made about it.

## The one path that exists

```solidity
emergencyWithdrawERC721(address token, address to, uint256 tokenId)  // 0xb72b85a1
```

Simulated against live chain state via `eth_call`:

```
from 0x9bA1093F…b65990 (user)   → revert "Ownable: caller is not the owner"
from 0xC0DE2EA0…C46eFA31 (owner) → revert "Pausable: not paused"
```

Two modifiers: `onlyOwner` and `whenPaused`. The owner can return the NFT after
pausing the vault. Returning the NFT returns full control of the position —
nothing else in the vault is touched.

## Precedent: this has been done three times

Each recovery is a three-transaction sequence from the owner EOA
`0xC0DE2EA034E33e841CB94874C2bC6a10C46eFA31`, executed within the same minute:
`pause()` → `emergencyWithdrawERC721()` → `unpause()`.

| Date (UTC) | Position returned | Returned to | Transaction |
|---|---|---|---|
| 2026-08-02 16:12 | `178703` | `0x7f1f47a0…6893f99` | [`0xcdae06ec…26025334`](https://hyperevmscan.io/tx/0xcdae06ec5c48a359cbcc8a91a37c587710a5b2f82235d77d4086531826025334) |
| 2026-09-21 06:18 | `189615` | `0x18333526…42f9a6dd` | [`0xe8840ba0…cdf42a760`](https://hyperevmscan.io/tx/0xe8840ba03f6831f2003eca2fe5f298a93bb739501fdc7b73412b20bcdf42a760) |
| 2026-10-02 23:49 | `190172` | `0x688ed16a…6dbde2f5` | [`0x46abaad8…514802b9`](https://hyperevmscan.io/tx/0x46abaad8ca9a25474cfbb6d288ed85b22e788550417889529e7bf95a514802b9) |

In all three cases the destination is the wallet that held the corresponding
`DPV-HS` receipt. These were user recoveries, not internal transfers.

## The request

```solidity
emergencyWithdrawERC721(
  0x6eDa206207c09e5428F281761DdC0D300851fBC8,  // Hyperswap V3 Positions NFT-V1
  0x9bA1093FFab5C6DFa608C3940e1eCdE2a7b65990,  // the affected wallet
  193999
);
```

Ownership of the wallet can be proven by signed message on request, immediately.

## Reproduce every claim yourself

Everything above is verifiable from a public RPC in under a minute — no trust
required. See [`verify.sh`](verify.sh).

## Note for the HyperSwap team: the Discord invite

The invite `discord.gg/hyperswap`, published in the official documentation and
hardcoded in the `app.hyperswap.exchange` bundle, currently resolves to:

| | |
|---|---|
| Server created | 2026-12-06 13:06 UTC |
| Members | 17 (2 online) |
| Boosts | 14 — exactly the Tier 3 minimum required to claim a vanity URL |
| Only landing channel | `✅┃verify` |
| Icon | a copy of the official HyperSwap logo |

Issue [#1](https://github.com/HyperSwap-Labs/how-tos-burn-and-earn-v3/issues/1)
in the team's own repository reported the invite as *invalid* on 2026-11-19 and
received no reply. A vanity URL can only be claimed once the previous holder
releases it. It appears the official invite was re-registered by a third party.

**Users: a legitimate Discord verification never asks you to connect a wallet or
sign a message.** Do not interact with that server.

## Contact

Issue [#2](https://github.com/HyperSwap-Labs/how-tos-burn-and-earn-v3/issues/2)
in `HyperSwap-Labs/how-tos-burn-and-earn-v3`, or an issue in this repository.

---

## Outcome

| | |
|---|---|
| Recovery transaction | [`0x8b535432…3a0128a2`](https://hyperevmscan.io/tx/0x8b535432b56e285d2b547344ac3fdb464d7b51d37ff148906a0706df3a0128a2) |
| Date | 2026-12-18, 11:59 UTC |
| Returned to | `0x9bA1093FFab5C6DFa608C3940e1eCdE2a7b65990` |
| Liquidity on return | `585,279,903,536,871` — unchanged |
| Tick range on return | −297,577 / −295,663 — unchanged |
| Days locked | 8 |

### What actually worked

Four channels were tried. Three produced nothing:

- **Discord** — the invite in the official docs was unreachable (see the note above).
- **GitHub issues** — no maintainer has ever replied in the `how-tos-*` repos.
- **X / Twitter** — DMs closed.

What worked was a **support ticket in the Hyperliquid Discord**, where a
moderator pinged the HyperSwap team directly. Access to HyperSwap's own Discord
followed, and the recovery was executed the same day.

### If this happened to you

1. Stop. The principal is not recoverable by you — no function in the vault
   allows it, and `decreaseLiquidity` does not exist in its bytecode. Only the
   contract owner can return the position NFT.
2. Document the case: wallet, transaction hash, position id, receipt id, and the
   precedent recoveries listed above. Precedents are what turn the request from
   a favour into routine.
3. Own the mistake in writing. The contract did what it says it does.
4. Go through the Hyperliquid Discord ticket system if HyperSwap is unreachable.
5. **Never** connect a wallet, sign an unreadable message, or respond to a DM
   offering to help you recover funds. Every single one of those is a thief.
