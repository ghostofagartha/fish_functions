function vault-on
    # We add '-t btrfs' to force the correct driver
    sudo mount -t btrfs -o compress=zstd:3,nosuid,nodev,subvol=@blackarch /dev/nvme0n1p5 /blackarch
    if test $status -eq 0
        echo "Vault Mounted: Btrfs subvolume is now active."
    else
        echo "Mount failed. Check dmesg for details."
    end
end
