# Inventário de discos

Gerado em 2026-12-02 06:31 no Linux por `scripts/linux/inventario-discos.sh`.

## Discos e partições
```
NAME                SIZE TYPE FSTYPE      LABEL     MOUNTPOINTS     MODEL
sda                 1,8T disk                                       WDC WD20EZAZ-00L9GB0
├─sda1               16M part                                       
├─sda2              1,7T part ntfs                                  
└─sda3              100G part LVM2_member                           
  └─vg--hdd-jogos   100G lvm  ext4        jogos-hdd /mnt/jogos-hdd  
sdb               447,1G disk                                       KINGSTON SA400S37480G
├─sdb1              100M part vfat                                  
├─sdb2               16M part                                       
├─sdb3              391G part ntfs                                  
├─sdb4              994M part ntfs                                  
├─sdb5                1G part vfat                  /boot/efi       
├─sdb6               50G part btrfs                 /var/lib/docker 
│                                                   /var/log        
│                                                   /home           
│                                                   /var/cache      
│                                                   /               
└─sdb7                1G part ext4                  /boot           
sdc               894,3G disk                                       KINGSTON SA400S37960G
├─sdc1               16M part                                       
├─sdc2            829,2G part ntfs                                  
└─sdc3               65G part LVM2_member                           
  └─vg--ssd-jogos    65G lvm  ext4        jogos-ssd /mnt/jogos-ssd  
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
	Total devices 1 FS bytes used 10.80GiB
	devid    1 size 50.00GiB used 18.02GiB path /dev/sdb6
Overall:
    Device size:		          50.00GiB
    Device allocated:		          18.02GiB
    Device unallocated:		          31.98GiB
    Device missing:		           0.00GiB
    Device slack:		           0.00GiB
    Used:			          11.23GiB
    Free (estimated):		          37.60GiB	(min: 21.61GiB)
    Free (statfs, df):		          37.60GiB
    Data ratio:			              1.00
    Metadata ratio:		              2.00
    Global reserve:		           0.04GiB	(used: 0.00GiB)
    Multiple profiles:		                no

Data,single: Size:16.01GiB, Used:10.38GiB (64.85%)
   /dev/sdb6	  16.01GiB

Metadata,DUP: Size:1.00GiB, Used:0.42GiB (42.27%)
   /dev/sdb6	   2.00GiB

System,DUP: Size:0.01GiB, Used:0.00GiB (0.20%)
   /dev/sdb6	   0.02GiB

Unallocated:
   /dev/sdb6	  31.98GiB
```

## LVM (jogos)
```
  PV         VG     Fmt  Attr PSize   PFree
  /dev/sda3  vg-hdd lvm2 a--  100,00g    0 
  /dev/sdc3  vg-ssd lvm2 a--   65,00g    0 

  VG     #PV #LV #SN Attr    VSize   VFree
  vg-hdd   1   1   0 wz--n-- 100,00g    0 
  vg-ssd   1   1   0 wz--n--  65,00g    0 

  LV    VG     Attr       LSize   Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  jogos vg-hdd -wi-ao---- 100,00g                                                    
  jogos vg-ssd -wi-ao----  65,00g                                                    
```

## Uso
```
Sist. Arq.                Tipo   Tam. Usado Disp. Uso% Montado em
/dev/sdb6                 btrfs   50G   12G   38G  24% /
/dev/sdb6                 btrfs   50G   12G   38G  24% /var/cache
/dev/sdb6                 btrfs   50G   12G   38G  24% /home
/dev/sdb6                 btrfs   50G   12G   38G  24% /var/log
/dev/sdb7                 ext4   974M  173M  735M  19% /boot
/dev/sdb5                 vfat  1023M  200K 1023M   1% /boot/efi
/dev/sdb6                 btrfs   50G   12G   38G  24% /var/lib/docker
/dev/mapper/vg--hdd-jogos ext4    98G   32K   97G   1% /mnt/jogos-hdd
/dev/mapper/vg--ssd-jogos ext4    64G   32K   63G   1% /mnt/jogos-ssd
```
