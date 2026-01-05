function snap-manage
    set p5_dev /dev/nvme0n1p5
    set mnt /mnt/snap_admin

    # 1. Mount the p5 root to access the @snapshots subvolume
    if not test -d $mnt
        sudo mkdir -p $mnt
    end
    sudo mount -t btrfs -o subvolid=5 $p5_dev $mnt

    # 2. Categorized Listing
    echo "--- CENTRAL SNAPSHOT ARCHIVE (p5) ---"

    echo "💾 [System @]"
    ls $mnt/@snapshots/ | grep "@_backup" || echo "   (None)"

    echo "🏠 [Home @home]"
    ls $mnt/@snapshots/ | grep home_backup || echo "   (None)"

    echo "🛡️ [Vault @blackarch]"
    ls $mnt/@snapshots/ | grep "@blackarch_backup" || echo "   (None)"
    echo --------------------------------------

    # 3. User Input for Deletion
    read -P "Enter the FULL name of the snapshot to DELETE (or 'all' to wipe everything): " target

    if test "$target" = all
        echo "⚠️ WARNING: This will delete EVERY snapshot on p5."
        read -P "Are you absolutely sure? (y/n): " confirm
        if test "$confirm" = y
            # Loop through all items inside the @snapshots subvolume
            for s in $mnt/@snapshots/*
                if test -d $s
                    sudo btrfs subvolume delete $s
                end
            end
            echo "Archive cleared."
        end
    else if test -d "$mnt/@snapshots/$target"
        # Delete only the specific subvolume
        echo "Deleting snapshot: $target"
        sudo btrfs subvolume delete "$mnt/@snapshots/$target"
    else
        set_color red
        echo "Error: Snapshot '$target' not found."
        set_color normal
    end

    # 4. Cleanup
    sudo umount $mnt
    echo "Partition p5 unmounted."
end
