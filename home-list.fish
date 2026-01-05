function home-list
    set p5_dev /dev/nvme0n1p5
    set mount_point /mnt/vault_admin

    sudo mount -t btrfs -o subvolid=5 $p5_dev $mount_point
    echo "--- Your @home Restore Points ---"
    ls $mount_point/@snapshots/ | grep home_backup
    sudo umount $mount_point
end
