function vault-clear
    set p5_dev /dev/nvme0n1p5
    set mount_point /mnt/vault_admin

    # 1. Ensure mount point exists and mount the root of p5
    if not test -d $mount_point
        sudo mkdir -p $mount_point
    end

    sudo mount -t btrfs -o subvolid=5 $p5_dev $mount_point

    # 2. List the snapshots in the new nested path
    echo "--- Current Snapshots in @snapshots ---"
    # This lists only the folders inside the @snapshots subvolume
    ls $mount_point/@snapshots/
    echo ---------------------------------------

    # 3. Ask the user for input
    read -P "Type the snapshot name or 'all' to wipe everything: " target

    # 4. Process deletion
    if test "$target" = all
        echo "Wiping all snapshots..."
        # Deleting subvolumes requires the specific btrfs command
        for snap in $mount_point/@snapshots/@blackarch_backup_*
            if test -d $snap
                sudo btrfs subvolume delete $snap
            end
        end
    else if test -d "$mount_point/@snapshots/$target"
        echo "Deleting snapshot: $target"
        sudo btrfs subvolume delete "/.snapshots/$target"
    else
        set_color red
        echo "Error: Snapshot '$target' not found."
        set_color normal
    end

    # 5. Cleanup
    sudo umount $mount_point
    echo "Done. Partition unmounted."
end
