# Inventário de discos

Gerado em 2026-12-05 13:50 no Linux por `scripts/linux/inventario-discos.sh`.

## Discos e partições
```
NAME                SIZE TYPE FSTYPE      LABEL     MOUNTPOINTS     MODEL
sda                 1,8T disk                                       WDC WD20EZAZ-00L9GB0
├─sda1               16M part                                       
├─sda2              1,6T part ntfs                  /mnt/win-e      
├─sda3              100G part LVM2_member                           
│ └─vg--hdd-jogos   250G lvm  ext4        jogos-hdd /mnt/jogos-hdd  
└─sda4              150G part LVM2_member                           
  └─vg--hdd-jogos   250G lvm  ext4        jogos-hdd /mnt/jogos-hdd  
sdb               447,1G disk                                       KINGSTON SA400S37480G
├─sdb1              100M part vfat                                  
├─sdb2               16M part                                       
├─sdb3              391G part ntfs                                  
├─sdb4              994M part ntfs                                  
├─sdb5                1G part vfat                  /boot/efi       
├─sdb6               50G part btrfs                 /home           
│                                                   /var/cache      
│                                                   /var/log        
│                                                   /var/lib/docker 
│                                                   /               
└─sdb7                1G part ext4                  /boot           
sdc               894,3G disk                                       KINGSTON SA400S37960G
├─sdc1               16M part                                       
├─sdc2            679,2G part ntfs                  /mnt/win-d      
├─sdc3               65G part LVM2_member                           
│ └─vg--ssd-jogos   215G lvm  ext4        jogos-ssd /mnt/jogos-ssd  
└─sdc4              150G part LVM2_member                           
  └─vg--ssd-jogos   215G lvm  ext4        jogos-ssd /mnt/jogos-ssd  
zram0               7,5G disk swap        zram0     [SWAP]          
```

## Espaço livre por disco
```
/dev/sda
/dev/sdb
/dev/sdc
/dev/zram0
```

## Btrfs (sistema)
```
Label: none  uuid: 41cf92e3-c4c1-456e-89ac-8974cdebc147
	Total devices 1 FS bytes used 22.80GiB
	devid    1 size 50.00GiB used 27.02GiB path /dev/sdb6
Overall:
    Device size:		          50.00GiB
    Device allocated:		          27.02GiB
    Device unallocated:		          22.98GiB
    Device missing:		           0.00GiB
    Device slack:		           0.00GiB
    Used:			          23.37GiB
    Free (estimated):		          25.75GiB	(min: 14.26GiB)
    Free (statfs, df):		          25.75GiB
    Data ratio:			              1.00
    Metadata ratio:		              2.00
    Global reserve:		           0.05GiB	(used: 0.00GiB)
    Multiple profiles:		                no

Data,single: Size:25.01GiB, Used:22.23GiB (88.91%)
   /dev/sdb6	  25.01GiB

Metadata,DUP: Size:1.00GiB, Used:0.57GiB (57.04%)
   /dev/sdb6	   2.00GiB

System,DUP: Size:0.01GiB, Used:0.00GiB (0.20%)
   /dev/sdb6	   0.02GiB

Unallocated:
   /dev/sdb6	  22.98GiB
```

## LVM (jogos)
```
  PV         VG     Fmt  Attr PSize    PFree
  /dev/sda3  vg-hdd lvm2 a--   100,00g    0 
  /dev/sda4  vg-hdd lvm2 a--  <150,00g    0 
  /dev/sdc3  vg-ssd lvm2 a--    65,00g    0 
  /dev/sdc4  vg-ssd lvm2 a--  <150,00g    0 

  VG     #PV #LV #SN Attr    VSize    VFree
  vg-hdd   2   1   0 wz--n-- <250,00g    0 
  vg-ssd   2   1   0 wz--n-- <215,00g    0 

  LV    VG     Attr       LSize    Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  jogos vg-hdd -wi-ao---- <250,00g                                                    
  jogos vg-ssd -wi-ao---- <215,00g                                                    
```

## Uso
```
Sist. Arq.                Tipo   Tam. Usado Disp. Uso% Montado em
/dev/sdb6                 btrfs   50G   24G   26G  48% /
/dev/sdb6                 btrfs   50G   24G   26G  48% /var/lib/docker
/dev/sdb6                 btrfs   50G   24G   26G  48% /var/log
/dev/sdb6                 btrfs   50G   24G   26G  48% /var/cache
/dev/sdb6                 btrfs   50G   24G   26G  48% /home
/dev/sdc2                 ntfs3  680G  627G   53G  93% /mnt/win-d
/dev/sdb7                 ext4   974M  173M  735M  19% /boot
/dev/mapper/vg--ssd-jogos ext4   212G  2,8G  208G   2% /mnt/jogos-ssd
/dev/sdb5                 vfat  1023M  200K 1023M   1% /boot/efi
/dev/mapper/vg--hdd-jogos ext4   246G   91G  155G  37% /mnt/jogos-hdd
/dev/sda2                 ntfs3  1,6T  1,6T   75G  96% /mnt/win-e
```
