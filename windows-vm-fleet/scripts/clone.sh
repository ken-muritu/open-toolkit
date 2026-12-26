#!/usr/bin/env bash
# Clone one prepared Windows VM into other regions through incremental snapshots.
# usage: G=my-rg SRC=vm1 HOME_REGION=eastus ./clone.sh region:vm2 region:vm3 ...
set -euo pipefail
: "${G:?resource group}" "${SRC:?source VM}" "${HOME_REGION:?region of the source VM}"
SIZE=${SIZE:-Standard_B2s_v2}
q(){ az "$@" --only-show-errors -o tsv | tr -d '\r'; }
disk=$(q vm show -g "$G" -n "$SRC" --query storageProfile.osDisk.managedDisk.id)
snap=$(q snapshot create -g "$G" -n clone-src -l "$HOME_REGION" --source "$disk" --incremental true --sku Standard_LRS --query id)
for pair in "$@"; do
  r=${pair%%:*}; n=${pair##*:}
  q snapshot show -g "$G" -n "clone-$r" --query id >/dev/null 2>&1 ||
    q snapshot create -g "$G" -n "clone-$r" -l "$r" --source "$snap" --incremental true --copy-start true --sku Standard_LRS --query id >/dev/null
  until [ "$(q snapshot show -g "$G" -n "clone-$r" --query completionPercent | cut -d. -f1)" = 100 ]; do sleep 20; done
  q disk create -g "$G" -n "${n}_os" -l "$r" --source "$(q snapshot show -g "$G" -n "clone-$r" --query id)" --sku StandardSSD_LRS --query provisioningState
  q vm create -g "$G" -n "$n" -l "$r" --attach-os-disk "${n}_os" --os-type windows --size "$SIZE" --security-type Standard --public-ip-sku Standard --nsg-rule NONE --query publicIpAddress
done
echo "Delete the clone-* snapshots when done; they are billed."
