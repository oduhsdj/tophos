# TophOS

**Arch Linux tabanlı, Hyprland odaklı masaüstü dağıtımı.**
Kod adı: **Boulder** · Sürüm: **2026.12**

TophOS; sade, hızlı ve tamamen Wayland üzerinde çalışan bir masaüstü deneyimi
sunmayı hedefler. Kurulum sırasında üç farklı Hyprland kurulumundan birini
seçebilirsin:

| Seçenek | Açıklama | İnternet |
| --- | --- | --- |
| **TophOS Hyprland** | TophOS'un kendi sade Hyprland yapılandırması. Waybar, wofi, foot, mako, hyprpaper, hyprlock ve hypridle ile gelir. | Gerekmez |
| **Caelestia Shell** | Quickshell tabanlı, modern ve animasyonlu Caelestia masaüstü. | İlk açılışta gerekir |
| **end-4 dots (illogical-impulse)** | Toplulukta çok sevilen end-4 Hyprland yapılandırması. | İlk açılışta gerekir |

> **end-4** kurulum ekranında varsayılan olarak seçilidir. Caelestia ve end-4,
> AUR üzerinden kurulduğu için canlı ortamda değil, **ilk grafik oturumda**
> otomatik olarak kurulur. Bu sayede kurulum diski internet olmadan da
> tamamlanabilir. Kurulum başarısız olursa TophOS Hyprland tabanı çalışmaya
> devam eder ve bir sonraki açılışta yeniden dener.

---

## Özellikler

- **Arch Linux (rolling)** tabanı, resmî `[core]` ve `[extra]` depoları.
- **Hyprland** varsayılan ve tek masaüstü ortamı (X11 oturumu yok).
- Hyprland **0.55+ Lua yapılandırması** (`~/.config/hypr/hyprland.lua`).
- **SDDM** oturum yöneticisi, Wayland oturumu.
- **PipeWire** ses, **NetworkManager** ağ, **BlueZ** Bluetooth.
- **zram** ile bellek sıkıştırma, `fstrim.timer` ile SSD bakımı.
- Türkçe kurulum arayüzü (`dialog` tabanlı TUI).
- **BIOS (Syslinux)** ve **UEFI (systemd-boot)** önyükleme.
- Kurulan sistemde **GRUB** (BIOS ve UEFI).
- TophOS'a özel duvar kağıdı, logo, renk paleti ve Waybar teması.
- Çevrimdışı kurulum desteği: seçilen masaüstü ilk açılışta kurulur.

## Gereksinimler

### Derleme

- Arch Linux (veya Arch tabanlı bir dağıtım)
- `archiso` paketi
- Root yetkisi
- En az ~10 GB boş disk alanı
- Derleme sırasında internet (paketleri indirmek için)

```bash
sudo pacman -S --needed archiso
```

Arch dışı bir sistemde derlemek için `scripts/build-in-container.sh`
(podman/docker, `--privileged`) kullanılabilir. Windows'ta doğrudan derleme
desteklenmez; WSL2 içinde bir Arch kurulumu veya bir Linux sanal makinesi
kullan.

### Hedef sistem

- x86_64 bilgisayar
- En az 4 GB RAM (8 GB önerilir)
- En az 25 GB sanal disk (VirtualBox varsayılanı 10 GB'dir; kurulum için
  yetersizdir)
- İnternet (Caelestia / end-4 seçildiyse ilk açılışta)

## Derleme

Proje Windows'tan kopyalandıysa çalıştırma izinlerini bir kez ver:

```bash
chmod +x build.sh scripts/*.sh
```

```bash
sudo ./build.sh
```

Çıktı: `out/tophos-YYYY.MM.DD-x86_64.iso` ve `.sha256` dosyası.

Seçenekler:

```bash
sudo ./build.sh --clean        # work/ ve out/ temizle
sudo ./build.sh --keep         # çalışma dizinini koru
sudo ./build.sh -o /path/out   # çıktı dizinini değiştir
```

Konteyner ile:

```bash
./scripts/build-in-container.sh
```

Statik kontroller (bash/luac/shellcheck varsa):

```bash
./scripts/lint.sh
```

### Hızlı test (QEMU)

```bash
qemu-system-x86_64 \
  -enable-kvm -cpu host -smp 4 -m 4096 \
  -cdrom out/tophos-*.iso -boot d
```

UEFI testi için OVMF (`edk2-ovmf`) ile:

```bash
qemu-system-x86_64 \
  -enable-kvm -cpu host -smp 4 -m 4096 \
  -bios /usr/share/edk2/x64/OVMF.4m.fd \
  -cdrom out/tophos-*.iso -boot d
```

## ISO'yu USB'ye yazma

```bash
sudo dd if=out/tophos-*.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

`/dev/sdX` yerine USB diskinin doğru aygıt adını yaz. Windows'ta Rufus veya
balenaEtcher kullanılabilir.

## Canlı oturum

- Kullanıcı: **`toph`**
- Parola: **`toph`**
- Sudo parolasız çalışır.

Canlı ortam SDDM ile otomatik açılır ve Hyprland başlar. Hyprland başladığında
kurulum sihirbazı otomatik olarak bir terminalde açılır. Kurulumu daha sonra
başlatmak için uygulama menüsünden **TophOS Kurulum**'u seçebilirsin.

Grafik oturum açılamazsa `Ctrl+Alt+F2` ile canlı TTY'ye geçip
`sudo tophos-installer` komutunu çalıştırabilirsin.

## Kurulum akışı

1. Hedef disk seçimi (canlı ISO'nun bulunduğu disk listeden çıkarılır).
2. Hostname, kullanıcı adı ve parola.
3. Saat dilimi (bölge → şehir).
4. Masaüstü seçimi.
5. Ekran çözünürlüğü ve arayüz ölçeği (imleç boyutu dahil).
6. Kurulum özeti ve onay.
7. Disk bölümlendirme:
   - UEFI: 512 MiB ESP (FAT32) + kalan alan ext4 kök
   - BIOS: 1 MiB BIOS boot + kalan alan ext4 kök
8. Canlı kök dosya sisteminin `rsync` ile hedefe kopyalanması.
9. `arch-chroot` ile kullanıcı, saat dilimi, yerel ayarlar, donanım sürücüleri,
   initramfs, GRUB ve servislerin yapılandırılması.
10. Masaüstü seçiminin ve ekran ayarlarının uygulanması.
11. Yeniden başlatma.

Kurulum günlüğü: `/var/log/tophos-install.log`.

## Ekran ayarları

Kurulum sihirbazı çözünürlük ve arayüz ölçeğini sorar; seçim hem Hyprland'a
hem de imleç boyutuna uygulanır:

- `~/.config/hypr/display.lua` — Hyprland monitör kuralı ve imleç boyutu
- `/etc/tophos/display.conf` — seçimin kalıcı kaydı

Çözünürlük için **Otomatik** çoğu sistemde en doğru sonucu verir. Monitörün
desteklemediği bir mod seçilirse Hyprland desteklenen en yakın moda döner.
Ölçek `auto`, `1`, `1.25`, `1.5`, `1.75` veya `2` olabilir.

Ayarları sonradan değiştirmek için `/etc/tophos/display.conf` dosyasını
düzenleyip yeniden uygula:

```bash
sudo nano /etc/tophos/display.conf
sudo /usr/local/lib/tophos/apply-display "$USER"
```

Hyprland açıkken `Super + Shift + R` ile yapılandırmayı yeniden yükle.

## Donanım sürücüleri

Kurulum sırasında internet varsa `tophos-drivers` otomatik çalışır:

- **Firmware:** `linux-firmware`, `sof-firmware`, `alsa-ucm-conf`
- **Intel:** `intel-media-driver`, `libva-intel-driver`
- **AMD:** `mesa`, `vulkan-radeon`, `libva-mesa-driver`
- **NVIDIA:** Turing ve üzeri için `nvidia-open`, eskiler için `nvidia`;
  `modeset=1`, `fbdev=1`, initramfs modülleri ve çekirdek parametresi
  otomatik yapılandırılır
- **Sanal makine:** VirtualBox (`vboxservice`), VMware (`vmtoolsd`),
  QEMU/KVM (`qemu-guest-agent`, `spice-vdagent`)

Bir sürücü kurulamazsa kurulum durmaz; günlük: `/var/log/tophos-drivers.log`.
Sonradan elle çalıştırmak için:

```bash
sudo tophos-drivers
```


## Masaüstü kurulumu (kurulum sonrası)

TophOS her durumda çalışan bir **düz Hyprland** tabanı kurar. Caelestia veya
end-4 seçildiyse:

- İlk oturum açılışında `tophos-pending-setup` otomatik çalışır.
- Kurulum bir terminal penceresinde ilerler ve günlük tutar.
- Başarılı olursa `/var/lib/tophos/shell-ready` yazılır.
- Başarısız olursa düz masaüstü geri yüklenir; bir sonraki açılışta tekrar
  denenir.

Seçimi elle değiştirmek için:

```bash
sudo tophos-deploy-shell caelestia <kullanıcı>
sudo tophos-deploy-shell end4 <kullanıcı>
sudo tophos-deploy-shell plain <kullanıcı>
```

Günlük: `/var/log/tophos-setup.log`.

## Kısayollar (TophOS Hyprland)

| Kısayol | İşlev |
| --- | --- |
| `Super + Return` | Terminal (foot) |
| `Super + D` | Uygulama menüsü (wofi) |
| `Super + E` | Dosya yöneticisi (thunar) |
| `Super + W` | Tarayıcı (firefox) |
| `Super + Q` | Pencereyi kapat |
| `Super + F` | Tam ekran |
| `Super + V` | Pencereyi yüzdür |
| `Super + L` | Ekranı kilitle |
| `Super + Esc` | Güç menüsü |
| `Super + 1..0` | Çalışma alanına geç |
| `Super + Shift + 1..0` | Pencereyi çalışma alanına taşı |
| `Super + S` | Scratchpad |
| `Print` | Ekran görüntüsü |
| `Super + Shift + X` | Bölge seçerek panoya kopyala |
| `Super + Shift + P` | Bölge seçip düzenle (swappy) |

Kişisel ayarlar: `~/.config/hypr/user.lua`

## Proje yapısı

```text
.
├── build.sh                     # ISO derleme
├── iso/
│   ├── profiledef.sh            # archiso profil tanımı
│   ├── packages.x86_64          # ISO paket listesi
│   ├── pacman.conf              # pacman yapılandırması
│   ├── syslinux/                # BIOS önyükleme
│   ├── efiboot/                 # UEFI (systemd-boot)
│   ├── grub/                    # yedek GRUB yapılandırması
│   └── airootfs/
│       ├── etc/                 # sistem yapılandırmaları
│       ├── root/
│       │   └── customize_airootfs.sh
│       ├── usr/local/bin/       # tophos-* betikleri (installer, drivers, ...)
│       ├── usr/local/lib/tophos/# lib.sh, postinstall, apply-display
│       └── usr/share/tophos/    # marka, duvar kağıdı, masaüstü iskeleti
├── scripts/
│   ├── build-in-container.sh
│   ├── lint.sh
│   └── make-assets.py           # logo/duvar kağıdı üretimi (Pillow)
└── README.md
```

## Sorun giderme

### Kurulum 3. adımda duruyor / "yeterli boş alan yok"

TophOS canlı kök dosya sistemini hedefe kopyalar; bu işlem yaklaşık 6-8 GB
yer kaplar. VirtualBox'ta diski **en az 25 GB** yap:

`Ayarlar → Depolama → Sanal sabit disk → Boyut`

Kurulum artık disk alanını önceden denetler ve yetersizse hangi komutun
başarısız olduğunu günlükte gösterir:

- Kurulum günlüğü: `/var/log/tophos-install.log`
- Hata penceresinde günlüğün son 300 satırı gösterilir.

### Yeniden başlatınca siyah ekran

1. Önce diskin gerçekten kurulduğundan emin ol: kurulum tamamlanmadan
   yeniden başlatıldıysa disk boş olur ve siyah ekran görülür. Kurulumu
   sonuna kadar çalıştır.
2. GRUB menüsü 5 saniye görünür. Menü görünmüyorsa VM'in UEFI/BIOS
   önyükleme sırasını kontrol et (VirtualBox: `Sistem → Anakart`).
3. Açılış iletileri artık gizlenmiyor (`loglevel=4`); takıldığı yeri
   görebilirsin.
4. Grafik oturum açılmazsa `Ctrl+Alt+F2` ile ikinci TTY'ye geçip kullanıcı
   adın ve parolanla giriş yap. Ardından:

   ```bash
   systemctl status sddm
   journalctl -b -p err
   ls -l ~/.config/hypr
   ```

   Hyprland'ı elle denemek için:

   ```bash
   Hyprland
   ```

5. TophOS oturum sarmalayıcısı (`tophos-session`) Hyprland donanım
   oluşturucuyla açılamazsa oturumu bir kez yazılım oluşturucuyla
   (pixman/llvmpipe) yeniden dener. Deneme günlüğü:
   `~/.local/state/tophos/session.log`.
6. openSUSE/VirtualBox'ta 3B hızlandırma sorun çıkarırsa VM ayarlarından
   `Görüntü → Grafik Denetleyicisi: VMSVGA` ve `3B Hızlandırma: Açık`
   seçebilirsin. `virtualbox-guest-utils` ISO'ya dahildir.

## Bilinen sınırlamalar

- Caelestia ve end-4 kurulumu AUR/pacman kullanır; kurulum sırasında
  internet gerekir. Bağlantı yoksa ilk açılışta yeniden denenir.
- end-4 ve Caelestia kurulumları üçüncü taraf betiklerdir; üst kaynaklarda
  yapılan değişiklikler TophOS'u etkileyebilir.
- Şifreleme (LUKS), LVM, btrfs alt birimleri ve çift önyükleme bu sürümde
  otomatik desteklenmez (tek disk, düz ext4).
- NVIDIA kapalı kaynak sürücü yalnızca kurulum sırasında internet varsa
  otomatik kurulur; yoksa açık kaynak `nouveau` kullanılır. Sonradan elle:
  `sudo tophos-drivers`.
- ISO yalnızca x86_64 mimarisini hedefler.

## Lisans

MIT — bkz. [LICENSE](LICENSE).
