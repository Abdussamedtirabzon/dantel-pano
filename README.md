# Dantel Pano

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
Pano geçmişi yalnızca oturum süresince `$XDG_RUNTIME_DIR` içinde tutulur. Parola yöneticisinin
“gizli” işaretlediği içerik gösterilmez; başka yerden kopyalanan parolalar ekranda görünebilir.

## Lisans
MIT
