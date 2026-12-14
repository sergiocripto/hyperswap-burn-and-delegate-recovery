#!/usr/bin/env bash
# Verify every claim in the README against a public HyperEVM RPC. No trust required.
set -e
RPC=https://rpc.hyperliquid.xyz/evm
VAULT=0x744c89b7b7f8cb1e955b1dcd842a5378d75c96dc
NFPM=0x6eda206207c09e5428f281761ddc0d300851fbc8
USER=0x9ba1093ffab5c6dfa608c3940e1ecde2a7b65990

call () { curl -s -X POST $RPC -H 'Content-Type: application/json' \
  -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"eth_call\",\"params\":[$1,\"latest\"]}"; }

echo "1. Position #193999 is owned by the vault:"
call "{\"to\":\"$NFPM\",\"data\":\"0x6352211e000000000000000000000000000000000000000000000000000000000002f5cf\"}"

echo; echo "2. Receipt DPV #280 is owned by the user:"
call "{\"to\":\"$VAULT\",\"data\":\"0x6352211e0000000000000000000000000000000000000000000000000000000000000118\"}"

echo; echo "3. emergencyWithdrawERC721 from the user -> Ownable revert:"
call "{\"from\":\"$USER\",\"to\":\"$VAULT\",\"data\":\"0xb72b85a10000000000000000000000006eda206207c09e5428f281761ddc0d300851fbc80000000000000000000000009ba1093ffab5c6dfa608c3940e1ecde2a7b65990000000000000000000000000000000000000000000000000000000000002f5cf\"}"

echo; echo "4. decreaseLiquidity (0x0c49ccbe) is absent from the vault bytecode:"
curl -s -X POST $RPC -H 'Content-Type: application/json' \
  -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"eth_getCode\",\"params\":[\"$VAULT\",\"latest\"]}" \
  | grep -c 0c49ccbe || echo "0  <- not present anywhere"
