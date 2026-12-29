# LACP link selection lab

Three links, room for two, and each switch prefers a different pair. The same topology on two vendors, from [Link Aggregation Deep Dive, Part 3](https://routerjockey.com/lacp-keys-and-selection/).

| Link | Port on both switches | sw1 port priority | sw2 port priority |
|---|---|---|---|
| A | 1 | 127 | 127 |
| B | 2 | 127 | 0 |
| C | 3 | 0 | 127 |

Lower is better. 802.1AX says the switch with the lower System ID (system priority, then MAC) decides, so sw1 in control should give you A+C and sw2 in control should give you A+B.

The images aren't included. [Labs as Code, Part 2](https://routerjockey.com/labs-as-code-part-2/) covers importing cEOS, and the Cat9kv image builds with [vrnetlab](https://github.com/srl-labs/vrnetlab).

## Arista

Tested with cEOS 4.36.1F and netlab 26.10.

```bash
cd arista
netlab up
./flap.sh "3 2 1"   # one link at a time, in that order
./flap.sh "1 3 2"
./flap.sh all       # all three at the same instant
netlab down --cleanup
```

With only `max-links` set, the first two links up win, and `all` can leave the two switches picking different pairs with one working link. Add `port-channel member priority preemptive` under `Port-Channel1` on both switches, then try it with the cap and the preemption on one switch only.

## Cisco

Tested with Cat9kv 17.18.02 and containerlab 0.75. Each switch takes 18 GB of RAM and 4 vCPUs, and about five minutes to boot. Change the image tag in `topology.clab.yml` if yours is different.

```bash
cd cisco
sudo containerlab deploy -t topology.clab.yml
ssh admin@clab-lacp9k-sw1     # password admin
```

If SSH doesn't answer, use the serial console. In one run the switches came up without their management address.

```bash
docker exec -it clab-lacp9k-sw1 telnet localhost 5000
```

Find out who's in control with `show lacp sys-id`, and see the result with `show etherchannel summary`. Then set `lacp system-priority 100` on the other switch and watch the pair change.

```bash
sudo containerlab destroy -t topology.clab.yml --cleanup
```
