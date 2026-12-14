# Wallpaper credits

Japanese landscape prints from the early 20th century (*shin-hanga*), by **Kawase Hasui** (川瀬巴水, 1883–1957) and **Takahashi Shōtei** (高橋松亭, 1871–1945). They're museum and library scans, each tagged public domain on Wikimedia Commons.

The cropped originals are in `wallpapers/originals/`. To fetch and crop them again from the source scans:

```sh
python3 -I tools/commons_fetch.py wallpapers/sources.txt ~/.local/share/kiri/wallpapers/download 3840
tools/grade-wallpapers        # crops (wallpapers/crops.tsv) → originals/, graded/, thumbs/
```

| # | File | Title | Artist | Published | Source scan | Commons page |
|---|---|---|---|---|---|---|
| 01 | `01-kiri-no-miyajima` | Kiri no Miyajima (Miyajima in Mist) | Kawase Hasui | 1947 | Rijksmuseum AK-MAK-1629 | [link](https://commons.wikimedia.org/wiki/File:Miyajima_in_de_mist_Kiri_no_Miyajima_(titel_op_object),_AK-MAK-1629_(cropped).jpg) |
| 02 | `02-narusawa-fuji` | Narusawa no Fuji (Fuji from Narusawa) | Kawase Hasui | 1936 | Rijksmuseum RP-P-1968-276 | [link](https://commons.wikimedia.org/wiki/File:Fuji_vanaf_het_dorp_Narusawa_Narusawa_no_Fuji_(titel_op_object),_RP-P-1968-276_(cropped).jpg) |
| 03 | `03-ushibori-snow-night` | Ushibori | Kawase Hasui | 1930 | Rijksmuseum RP-P-1994-51 | [link](https://commons.wikimedia.org/wiki/File:Ushibori_(titel_op_object),_RP-P-1994-51.jpg) |
| 04 | `04-ayase-river-snow` | Snow on Ayase River | Takahashi Shōtei | 1915 | Rijksmuseum RP-P-2016-66-8 | [link](https://commons.wikimedia.org/wiki/File:Snow_on_Ayase_river,_Rijksmuseum_RP-P-2016-66-8.jpg) |
| 05 | `05-matsushima-moon` | Tsuki no Matsushima (Moon over Matsushima) | Kawase Hasui | 1919 | via Commons | [link](https://commons.wikimedia.org/wiki/File:Tsuki_no_Matsushima_by_Kawase_Hasui.jpg) |
| 06 | `06-hashidate-snow` | Yuki no Hashidate (Souvenirs of Travel II) | Kawase Hasui | 1921 | Smithsonian NMAA | [link](https://commons.wikimedia.org/wiki/File:Tabi_miyage_dai_nish%C5%AB,_Yuki_no_hashidate_by_Kawase_Hasui.jpg) |
| 07 | `07-kiso-suhara-rain` | Kiso no Suhara (Collection of Japanese Scenery) | Kawase Hasui | 1925 | via Commons | [link](https://commons.wikimedia.org/wiki/File:Nihon_f%C5%ABkei_sensh%C5%AB,_Kiso_no_Suhara_by_Kawase_Hasui.jpg) |
| 08 | `08-akashi-after-rain` | Akashi-chō after Rain (Twenty Views of Tokyo) | Kawase Hasui | 1928 | National Diet Library 2586549 | [link](https://commons.wikimedia.org/wiki/File:NDL-DC_2586549-07_Kawase_Hasui_S03_crd.jpg) |
| 09 | `09-snow-at-tsukishima` | Snow at Tsukishima (Twenty Views of Tokyo) | Kawase Hasui | 1930 | National Diet Library 2586549 | [link](https://commons.wikimedia.org/wiki/File:NDL-DC_2586549-35_Kawase_Hasui_S05_crd.jpg) |
| 10 | `10-shiba-park-snow` | Shiba Park in Snow | Kawase Hasui | 1931 | National Diet Library 2586549 | [link](https://commons.wikimedia.org/wiki/File:NDL-DC_2586549-36_Kawase_Hasui_S0601_crd.jpg) |
| 11 | `11-omori-coast` | Ōmori Coast (Twenty Views of Tokyo) | Kawase Hasui | 1930 | National Diet Library 2586550 | [link](https://commons.wikimedia.org/wiki/File:NDL-DC_2586550-07_Kawase_Hasui_S05_crd.jpg) |

**Licence.** Every file above carries a public-domain tag on Commons. Takahashi Shōtei
died in 1945. Kawase Hasui died in 1957, so his work entered the Japanese public domain in 2008
under the life + 50 rule then in force; Japan's 2018 extension to life + 70 was not
retroactive. The source institutions publish these scans as open data. Prints
published after 1930 (01, 02, 10) may have a different status in the United States, so check
before redistributing them.

**Processing.** The images are cropped to 16:9 to remove margins, cartouches and seals
(`wallpapers/crops.tsv`), resized to 2560×1440 with Lanczos and lightly unsharpened. The
*graded* versions add a muted ink-wash look: saturation 60 %, blacks lifted to
about 5 %, a gentle S-curve and fine monochrome grain. Press **G** in the wallpaper picker to
switch between the graded and original sets.
