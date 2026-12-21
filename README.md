darkfi-nodes
============

Public darkirc nodes run by anmol for the DarkFi network, reachable
over IPv4, IPv6 and Tor. Servers are created and configured with the
deploy kit from
[`contrib/deploy`](https://github.com/AnmolBansalDEV/darkfi/tree/contrib-deploy-v2/contrib/deploy),
pinned in `kit.ref`. One node also runs the testnet faucet bot.

## Layout

- `fleet/`: OpenTofu config. The regions are in `fleet.auto.tfvars`.
  The state is committed, encrypted with the `STATE_PASSPHRASE`
  secret.
- `hosts`: Ansible inventory, written by the deploy workflow.
- `onion/`: each node's onion service keys, encrypted with
  `STATE_PASSPHRASE`, so a rebuilt node keeps its onion address.
- `faucet/`: the faucet bot's unit, its address, and its wallet,
  encrypted with `STATE_PASSPHRASE`. The bot runs on `darkirc-fra`,
  from [`faucetbot.py`](https://github.com/AnmolBansalDEV/darkfi/blob/faucet-bot/bin/darkirc/script/bots/faucetbot.py)
  at `faucet.ref`.
- `updater/`: a daily timer on each node that installs the
  `darkirc-latest` release and rolls back if the node doesn't sync
  within 60 minutes.
- `darkirc.pick`: a commit from our fork applied on top of darkfi master
  when building darkirc. It makes syncing faster. Empty the file once
  it's merged upstream.
- `build/COMMIT`, `build/DRK`: the commits of the current releases.
- `drk.ref`: the drk commit the faucet runs.

## Workflows

- `build`: every Monday, builds darkirc from darkfi master in Debian
  12, checks that it runs and syncs on Debian 12 and 13, and
  publishes it as the `darkirc-latest` release. Skipped when neither
  master nor `darkirc.pick` has changed. Also builds drk at `drk.ref` as `drk-latest` when
  `drk.ref` changes.
- `deploy` (manual): applies `fleet/`, commits the state and
  `hosts`, restores onion keys, installs darkirc, the config and the
  updater on every node, commits new onion keys, then installs the
  faucet bot.
- `check`: daily, fails if a node is unreachable on port 9600 or
  still runs an old binary 36 hours after a release.

Nodes pick up new releases on their own within a day, at a random
time each. Run `deploy` after changing regions or the config.
It updates two nodes at a time. Set `serial` higher when adding many
new nodes.

## Secrets

In the `fleet` environment, restricted to `main`:

- `VULTR_API_KEY`
- `STATE_PASSPHRASE`: also kept outside GitHub. The state, onion keys
  and faucet wallet cannot be read without it.
- `SSH_PRIVATE_KEY`

## Running locally

```
$ scripts/kit.sh
$ export VULTR_API_KEY=... TF_VAR_state_passphrase=...
$ tofu -chdir=fleet init
$ tofu -chdir=fleet plan
```
