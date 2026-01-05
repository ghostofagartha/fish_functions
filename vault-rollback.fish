function vault-rollback
    set p5_dev /dev/nvme0n1p5
    set mount_point /mnt/vault_admin

    # 1. Ensure vault is OFF
    # We cannot rollback while @blackarch is being used
    if mountpoint -q /blackarch
        set_color red
        echo "Error: Vault is currently ON. Run 'vault-off' first."
        set_color normal
        return 1
    end

    # 2. Mount p5 root
    if not test -d $mount_point
        sudo mkdir -p $mount_point
    end
    sudo mount -t btrfs -o subvolid=5 $p5_dev $mount_point

    # 3. Show available snapshots from the new path
    echo "--- Available Restore Points in @snapshots ---"
    ls $mount_point/@snapshots/
    echo ---------------------------------------------

    # 4. Ask which one to restore
    read -P "Enter the snapshot name to restore: " target

    if test -d "$mount_point/@snapshots/$target"
        # 5. Remove the broken live vault
        echo "Removing current (broken) vault..."
        sudo btrfs subvolume delete $mount_point/@blackarch

        # 6. Create a fresh 'Live' copy from the snapshot
        # We make a NEW snapshot of the backup to become the new @blackarch
        echo "Restoring from $target..."
        sudo btrfs subvolume snapshot "$mount_point/@snapshots/$target" "$mount_point/@blackarch"

        set_color green
        echo "Rollback successful! You can now run 'vault-on'."
        set_color normal
    else
        set_color red
        echo "Error: Snapshot '$target' not found."
        set_color normal
    end

    # 7. Cleanup
    sudo umount $mount_point
end
