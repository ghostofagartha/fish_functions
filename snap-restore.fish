function snap-restore --argument snapshot_name
    if test -z "$snapshot_name"
        set_color red
        echo "Usage: snap-restore <snapshot_name>"
        echo "Example: snap-restore @_backup_2026-01-03_20-30"
        set_color normal
        return 1
    end

    set p5_dev /dev/nvme0n1p5
    set mount_point /mnt/snap_restore_tmp

    set_color yellow --bold
    echo "⚠️  WARNING: This will replace your current system with the snapshot!"
    set_color normal
    read -P "Are you sure? Type 'yes' to continue: " confirm

    if test "$confirm" != yes
        echo "Restore cancelled"
        return 0
    end

    # Create mount point
    sudo mkdir -p $mount_point

    # Mount
    sudo mount -t btrfs -o subvolid=5 $p5_dev $mount_point 2>/dev/null

    if test $status -ne 0
        set_color red
        echo "✗ Failed to mount $p5_dev"
        set_color normal
        return 1
    end

    sleep 0.5

    # Check if snapshot exists
    if not test -d "$mount_point/@snapshots/$snapshot_name"
        set_color red
        echo "✗ Snapshot not found: $snapshot_name"
        set_color normal
        echo "Available snapshots:"
        snap-list
        sudo umount $mount_point 2>/dev/null
        return 1
    end

    # Determine what type of snapshot this is
    if string match -q "@_backup_*" $snapshot_name
        set target_subvol "@"
        set snap_type system
    else if string match -q "home_backup_*" $snapshot_name
        set target_subvol "@home"
        set snap_type home
    else if string match -q "@blackarch_backup_*" $snapshot_name
        set target_subvol "@blackarch"
        set snap_type vault
    else
        set_color red
        echo "✗ Unknown snapshot type"
        set_color normal
        sudo umount $mount_point 2>/dev/null
        return 1
    end

    echo "Restoring $snap_type from $snapshot_name..."

    # Rename current subvolume to backup
    set backup_name "$target_subvol"_old_(date +%Y%m%d_%H%M)
    sudo mv $mount_point/$target_subvol $mount_point/$backup_name

    # Create new subvolume from snapshot
    sudo btrfs subvolume snapshot $mount_point/@snapshots/$snapshot_name $mount_point/$target_subvol

    if test $status -eq 0
        set_color green
        echo "✓ Restore successful!"
        echo "  Old subvolume backed up as: $backup_name"
        echo "  Please reboot for changes to take effect"
        set_color normal
    else
        set_color red
        echo "✗ Restore failed! Attempting rollback..."
        set_color normal
        sudo mv $mount_point/$backup_name $mount_point/$target_subvol
    end

    # Cleanup
    sudo umount $mount_point 2>/dev/null
end
