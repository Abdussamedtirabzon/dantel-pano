<img width="1920" height="990" alt="dantel-pano" src="https://github.com/user-attachments/assets/aec00d52-b3cf-45fe-9d60-373e53da42fc" />

<img width="1920" height="1079" alt="dantelpano" src="https://github.com/user-attachments/assets/410e73be-70ee-446d-89ed-0ea3f1ca8f90" />

https://github.com/user-attachments/assets/73592507-c8f3-4e90-a834-d86b6c9b246d


KDE Plasma 6 için ekranın üstünde duran, tutup çekilebilen dantel süsü ve pano kartları.
*A draggable lace overlay with clipboard cards for KDE Plasma 6 (Wayland).*

> Deneysel bir proje. Fedora 45 KDE üzerinde geliştiriliyor.

## Özellikler
- Farklı dantel modelleri, desenler, ağ örgüleri ve renkler
- Sol tıkla tutup çekilebilen kumaş fiziği
- Kopyalanan yazı ve resimler kart olur; karta tıklayınca yeniden kopyalanır
- Kartları dantelin altına saklama
- Uygulamaların üstünde gösterme (tıklamalar arkaya geçer, 🖐 düğmesiyle dokunulur)

## Gereksinimler
KDE Plasma 6 (Wayland), `wl-clipboard` 2.3+, `layer-shell-qt`, `plasma5support`

## Kurulum
```bash
sudo dnf install wl-clipboard
git clone https://github.com/Abdussamedtirabzon/dantel-pano.git
cd dantel-pano
sh install.sh
```
Sonra masaüstüne **Dantel Pano** bileşenini ekleyin.

## Geliştirme
`sh build.sh` gölgelendiricileri yeniden derler (`qt6-qtshadertools-devel` gerekir).

## Gizlilik
Pano geçmişi `~/.local/share/dantelpano` klasöründe saklanır (en fazla 30 öğe). Parola yöneticisinin
“gizli” işaretlediği içerik gösterilmez; başka yerden kopyalanan parolalar ekranda görünebilir.

## Lisans
MIT
