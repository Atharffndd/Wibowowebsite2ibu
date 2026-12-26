-- 0012: standarisasi tahap 2 (sekali jalan, 26 Des 2026). Disetujui pemilik.
-- Nama baku barang (Jenis + Merek + Varian + Ukuran), gabung sisa barang dobel, isi satuan (dus/sak/bal), HPP, stok awal, supplier.
-- Nama, satuan, harga & total yang TERCETAK di nota lama tidak berubah. Tidak ada yang dihapus.
-- Cadangan lengkap ada di schema bak_satuan (tidak terbuka lewat API).

create schema bak_satuan;
revoke all on schema bak_satuan from public, anon, authenticated;
lock table products, product_units, customers, suppliers, sales, sale_items, purchases, purchase_items, stock_movements, delivery_note_items in share row exclusive mode;
create table bak_satuan.products as select * from products;
create table bak_satuan.product_units as select * from product_units;
create table bak_satuan.customers as select * from customers;
create table bak_satuan.suppliers as select * from suppliers;
create table bak_satuan.sales as select * from sales;
create table bak_satuan.sale_items as select * from sale_items;
create table bak_satuan.purchases as select * from purchases;
create table bak_satuan.purchase_items as select * from purchase_items;
create table bak_satuan.stock_movements as select * from stock_movements;
create table bak_satuan.delivery_note_items as select * from delivery_note_items;

-- Daftar kerja (nama lama)
create table bak_satuan.t_gabung (dari text, ke text);
insert into bak_satuan.t_gabung select split_part(l,'|',1), split_part(l,'|',2) from unnest(string_to_array($d$Agar-Agar|Agar-Agar Plain
Ampas Kelapa (kg)|Ampas Kelapa
Ayam Giling|Daging Ayam Giling
Bawang Bombay (sak)|Bawang Bombay
Bawang putih|Bawang Putih Kulit
bawang putih|Bawang Putih Kulit
Beras Ketan Putih|Beras Ketan
Margarin Blueband|Blueband master
Bumbu Kacang Gado-Gado|Bumbu Gado-Gado
Bumbu Sate Tdk Pdas|Bumbu kacang Sate Tdk Pdas
Bumbu Racik Ayam (rcg)|Bumbu Racik Ayam (pcs)
MIx Vegetable|MIx Vegetable 4 sayur
Vegetable mix|MIx Vegetable 4 sayur
Sawi Cesim|Cesim
Daging Giling|Daging giling sapi
Daun Pandan (kg)|Daun Pandan
Edamame frozen import|Edamame Frozen
Susu Frisian Flag (110ml pcs)|Susu Frisian Flag (110ml dus)
Frisian Flag|Susu Frisian Flag (110ml dus)
Garam (pcs)|Garam
Garam Daun (bal)|Garam daun
Gula Merah|Gula Jawa
Gula Merah Bal|Gula Jawa
Indomie Goreng (dus)|Indomie Goreng
Jahe Giling|Jae Giling
Jamur Enoki (pcs)|Jamur Enoki
Kacang Oven Bima|Kacang Bima
Kacang Oven Bima (bal)|Kacang Bima
Kacang Koro (bal)|Kacang Koro
Kacang Polong (kg)|Kacang Polong
Kacang Kupas|Kacang Tanah Kupas
Kecap Indofood|Kecap Indofood 725ml
Kecap Inggris|Kecap Inggris (195ml)
Kecap Sedap (700ml)|Kecap Sedap
Keju Prochiz Spready (2kg)|Keju Spread Prochiz
Kemiri Bulat Utuh|Kemiri
Ketumbar Desaku 100 gr|Ketumbar Bubuk Desaku (100gr)
Kulit Tortilla Afinna 23cm|Kulit Tortilla Afinna
Lada bubuk curah|Lada bubuk
Lada Butir|Merica Butir
Minyak Goreng Kita Dus|Minyak kita
Mikita (dus)|Minyak kita
Minyak Goreng Kita L|Minyak kita
Minyak Goreng RB 1 liter|Minyak Goreng Rosebrand
Minyak Rosebrand 2liter|Minyak Goreng Rosebrand (2l)
Minyak rosebrand|Minyak Goreng Rosebrand (2l)
Minyak Sunco 2liter|Minyak Goreng Sunco
Minyak Wijen|Minyak Wijen (600ml)
Nori Sushi Roast Seawed (50)|Nori Lembar
Nutrijell (10gr)|Nutrijell plain 10gram
Tepung Panir (sak)|Tepung Panir
Tepung Roti Putih|Tepung Panir Putih
Roti Tawar pax|Roti Tawar (10)
Saos Tiram|Saori Tiram
Sambal delmonte jirigen|Saos Cabai Delmonte (jirigen)
Saos Cabai (sac)|Saos Delmonte Pedas (sac)
Susu Cimory|Susu Cimory 125ml
Susu Cimory (dus)|Susu Cimory 125ml
Susu Clevo pcs|Susu clevo full cream
Susu Dairy Champ|Susu Dairy Champ 1kg
Susu Evaporasi|Susu Evaporasi Tiga Sapi 500ml
Susu UHT Grenfield|Susu UHT Greenfield (dus)
Susu Indomilk 115ml|Susu Indomiik 115ml
Indomilk|Susu Indomiik 115ml
Susu Indomilk|Susu Indomiik 115ml
Susu Indomiik FullCream 115ml|Susu Indomiik 115ml
Susu UHT Indomilk FC (dus)|Susu Indomiik 115ml
Susu UHT Indomilk|Susu Indomiik 115ml
Susu Milk Life Kecil|Susu Milk Life (dus)
Susu UHT Kecil (dus)|Susu UHT Kecil
Susu Ultra Sekolah|Susu Sekolah Ultra 125ml
Susu Ultra Sekolah (dus)|Susu Sekolah Ultra 125ml
Susu Sekolah|Susu Sekolah Ultra 125ml
Susu Sekolah Pcs|Susu Sekolah Ultra 125ml
Susu Ultra (1l)|Susu UHT Ultra (1l)
Ultra Full Cream 1000ml|Susu UHT Ultra (1l)
Ultra Full Cream 1000ml pcs|Susu UHT Ultra (1l)
Ultra Full Cream 1000ml dus|Susu UHT Ultra (1l)
Susu Ultra Jaya (1l dus)|Susu UHT Ultra (1l)
Susu Ultra Jaya (125 ml)|Susu Ultra 125ml
Susu Ultra Jaya (125 ml dus)|Susu Ultra 125ml
Susu Ultra|Susu Ultra 125ml
Susu Ultra Milk|Susu Ultra 125ml
Susu Ultra Reg fc|Susu Ultra 125ml
Susu Ultra Reg fc (pcs)|Susu Ultra 125ml
Susu Ultra Jaya|Susu Ultra 125ml
Susu Ultra Jaya (dus)|Susu Ultra 125ml
Susu Ultra SAS|Susu Ultra 125ml
Tepung trigu dahlia|Tepung Terigu Dahlia
Tepung dahlia|Tepung Terigu Dahlia
Tepung Terigu Dahlia Kemasan|Tepung Terigu Dahlia
Tepung Terigu Segitiga Kemasan|Tepung Segitiga Kemasan
Tepung Segitiga|Tepung Segitiga Kemasan
Terasi ABC rcg|Trasi abc
Wijen Putih|Wijen butir$d$, E'\n')) l;
create table bak_satuan.t_nama (dari text, jadi text);
insert into bak_satuan.t_nama select split_part(l,'|',1), split_part(l,'|',2) from unnest(string_to_array($d$Agar Rasa Melon|Agar-Agar Melon
Apicol (dus)|Apicol
Ayam Frozen Dada|Ayam Dada Frozen
Ayam Frozen Paha Bawah|Ayam Paha Bawah Frozen
Ayam Frozen Sayap|Ayam Sayap Frozen
Daging Ayam Giling|Ayam Giling
Dada Filet|Ayam Dada Fillet
Paha Fillet|Ayam Paha Fillet
Bawang Putih Desaku (100gr)|Bawang Putih Bubuk Desaku 100gr
Bawang putih Desaku (rcg)|Bawang Putih Bubuk Desaku Sachet
Bawang Putih Desaku 250gram|Bawang Putih Bubuk Desaku 250gr
Bawang Putih Kupu|Bawang Putih Bubuk Kupu Pouch
Bawang Putih Kupu (130gr)|Bawang Putih Bubuk Kupu 130gr
Bawang Putih Kupu (64gr)|Bawang Putih Bubuk Kupu 64gr
Beras Ketan|Beras Ketan Putih
Beras sak biru|Beras Sak Biru
Blueband master|Margarin Blueband Master
Mentega Blueband|Margarin Blueband Kemasan
Jay’s Curry Powder|Bubuk Kari Jay's
Kari Bubuk Kupu|Bubuk Kari Kupu
Bumbu Gado-Gado|Bumbu Kacang Gado-Gado
Bumbu kacang Sate Tdk Pdas|Bumbu Kacang Sate Tidak Pedas
Indofood Bumbu Kare|Bumbu Kare Indofood
Bumbu Miso Putih (kg)|Bumbu Miso Putih
Bumbu Racik Ayam (pcs)|Bumbu Racik Ayam
Bumbu Rendang (sac)|Bumbu Rendang Sachet
Marinasi Desaku (100gr)|Bumbu Marinasi Desaku 100gr
Bun Mini|Bun Burger Mini
Burger Non Wijen|Bun Burger Non Wijen
Burger Wijen|Bun Burger Wijen
Palmia Royal Butter (200gr)|Butter Palmia Royal 200gr
California Mix Vegetable|Mix Vegetable California
Vegetablemix 3 Sayur|Mix Vegetable 3 Sayur
MIx Vegetable 4 sayur|Mix Vegetable 4 Sayur
Cesim|Sawi Cesim
Cream cheese anchor|Cream Cheese Anchor
Cup 90ml + Sendok Puding|Cup 90ml Dengan Sendok Puding
Daging giling sapi|Daging Sapi Giling
Beef Slice|Daging Sapi Slice (Beef Slice)
Slice daging|Daging Slice
Daun Kemangi|Daun Kemangi (ikat)
Daun Kunyit|Daun Kunyit (ikat)
FF 180ml|Susu Frisian Flag 180ml
Susu Frisian Flag (110ml dus)|Susu Frisian Flag 110ml
Susu UHT FF|Susu Frisian Flag UHT
French Fries|Kentang Goreng French Fries
Garam daun|Garam Daun
Dori|Ikan Dori
Dori fillet glaz 20%|Ikan Dori Fillet Glaze 20%
Dori fillet glaz 55%|Ikan Dori Fillet Glaze 55%
Gurame fillet|Ikan Gurame Fillet
Kakap fillet|Ikan Kakap Fillet
Lele|Ikan Lele
Lele Bersih|Ikan Lele Bersih
Lele Fillet|Ikan Lele Fillet
Patin Fillet|Ikan Patin Fillet
Jae Giling|Jahe Giling
Kacang Bima|Kacang Oven Bima
Kacang Koro Jaipong (bal)|Kacang Koro Jaipong
Kacang Polong (pcs)|Kacang Polong Kemasan
Katsubushi 50gr|Katsuobushi 50gr
Kecap asin Lee kumkee|Kecap Asin Lee Kum Kee
Kecap Bango|Kecap Bango Jirigen
Kecap bango 700gram|Kecap Bango 700gr
Kecap Inggris (195ml)|Kecap Inggris 195ml
Lea & Perrins Sauce|Kecap Inggris Lea & Perrins
Kecap Sedap|Kecap Sedap 700ml
Bubuk Keju|Keju Bubuk
Keju bubuk cheezzu|Keju Bubuk Cheezzu
Keju Chedar (2kg)|Keju Cheddar 2kg
Keju Chedar 170gr|Keju Cheddar 170gr
Keju Prochiz Ceddar (160gram)|Keju Cheddar Prochiz 160gr
Keju Prochiz Cheddar (Kg)|Keju Cheddar Prochiz
Keju prochiz oles|Keju Oles Prochiz
Keju Spread Prochiz|Keju Spready Prochiz
Krupuk Finna Udang|Kerupuk Udang Finna
Kerupuk Finna Bawang|Kerupuk Bawang Finna
Kerupuk Finna Pcs|Kerupuk Finna Kecil
Ketumbar Bubuk (rcg)|Ketumbar Bubuk Sachet
Ketumbar Bubuk Desaku (100gr)|Ketumbar Bubuk Desaku 100gr
Kikkoman Gochujang|Saos Gochujang Kikkoman
Kikkoman Okonomiyaki|Saos Okonomiyaki Kikkoman
Kikkoman Takoyaki (300ml)|Saos Takoyaki Kikkoman 300ml
Kikkoman Yakiniku|Saos Yakiniku Kikkoman
Knorr Ayam|Kaldu Ayam Knorr
Knorr Sapi|Kaldu Sapi Knorr
Royco Ayam 1kg|Kaldu Ayam Royco 1kg
Royco Ayam (220)|Kaldu Ayam Royco 220gr
Royco Sapi 1kg|Kaldu Sapi Royco 1kg
Masako Sapi|Kaldu Sapi Masako
Totole (40)|Kaldu Jamur Totole 40gr
Totole (80)|Kaldu Jamur Totole 80gr
Totole 200gr|Kaldu Jamur Totole 200gr
Totole 400gr|Kaldu Jamur Totole 400gr
Totole 1kg|Kaldu Jamur Totole 1kg
Kobis (butir)|Kobis
Kopi Good Day Capucino|Kopi Good Day Cappuccino
Kulit Lumpia lmbr|Kulit Lumpia Lembaran
Kulit Pangsit 11*11|Kulit Pangsit 11x11
Kulit Pangsit 7*7|Kulit Pangsit 7x7
Kulit Tortilla Afinna|Kulit Tortilla Afinna 23cm
Tortila Aladin|Kulit Tortilla Aladin
Kunyit Desaku (100 gr)|Kunyit Bubuk Desaku 100gr
Kunyit Desaku (sac)|Kunyit Bubuk Desaku Sachet
Kurmaa|Kurma (dus)
Lada bubuk|Lada Bubuk Curah
Merica Butir|Lada Butir (Merica)
Lada Putih Kupu|Lada Putih Bubuk Kupu
Lada Putih Ladaku (100gr)|Lada Putih Bubuk Ladaku 100gr
Lada Putih Ladaku (rcg)|Lada Putih Bubuk Ladaku Sachet
Lada Putih Ladaku (pcs)|Lada Putih Bubuk Ladaku Sachet (pcs)
Laos Parut|Lengkuas Parut
Macaroni Pipa|Makaroni Pipa
Macaroni Spiral|Makaroni Spiral
Madu TJ (Pouch)|Madu TJ Pouch
Margarin For Vita|Margarin Forvita
Margarine Amanda|Margarin Amanda
Margarine Amanda (475gr)|Margarin Amanda 475gr
Mayo kewpie|Mayonaise Kewpie
Mayonaise MC Lewis Hot n Spicy|Mayonaise McLewis Hot n Spicy
Mamasuka Hot Lava (jirigen)|Saos Hot Lava Mamasuka Jirigen
Mentai Kewpie|Saos Mentai Kewpie
Mentai Prima Agung (1kg)|Saos Mentai Prima Agung 1kg
Mentai Prima Agung (500gram)|Saos Mentai Prima Agung 500gr
Minyak kita|Minyak Kita 1 liter
Minyak Bimoli|Minyak Goreng Bimoli
Minyak Fortune (2l)|Minyak Goreng Fortune 2 liter
Minyak Goreng Fortune|Minyak Goreng Fortune 1 liter
Minyak goreng fortune bantal 1liter|Minyak Goreng Fortune Bantal 1 liter
Minyak Goreng Rosebrand|Minyak Goreng Rosebrand 1 liter
Minyak Goreng Rosebrand (2l)|Minyak Goreng Rosebrand 2 liter
Minyak riski|Minyak Goreng Riski
Minyak sania|Minyak Goreng Sania
Minyak Goreng Sovia|Minyak Goreng Sovia 1 liter
Minyak Goreng Sovia (2l)|Minyak Goreng Sovia 2 liter
Minyak Goreng Sunco|Minyak Goreng Sunco 2 liter
Minyak Tropical|Minyak Goreng Tropical 1 liter
Minyak Tropikal 2liter|Minyak Goreng Tropical 2 liter
Minyak Wijen (600ml)|Minyak Wijen 600ml
Minyak wijen lee kumkee 207ml|Minyak Wijen Lee Kum Kee 207ml
Nori Lembar|Nori Lembar isi 50
Nori Tabur (500)|Nori Tabur 500gr
Nutrijel Strawberry 10gram|Nutrijell Strawberry 10gr
Nutrijell plain 10gram|Nutrijell Plain 10gr
Panir Bable|Tepung Panir Bable
Panir Pelangi|Tepung Panir Pelangi
Crumble Panir|Tepung Panir Crumble
Crumble Panir Primera|Tepung Panir Crumble Primera
Pasta Lfonte|Pasta La Fonte
Pewarna Kupu|Pewarna Makanan Kupu
Pewarna Merah Kupu|Pewarna Makanan Kupu Merah
Pewarna Makanan (coklat)|Pewarna Makanan Coklat
Pewarna Makanan (hijau)|Pewarna Makanan Hijau
Pewarna Makanan (ungu)|Pewarna Makanan Ungu
Plastik Boyo (1/2)|Plastik Boyo 1/2
Plastik Boyo (1/4)|Plastik Boyo 1/4
Plum Saos Lee Kum Kee|Saos Plum Lee Kum Kee
Roti Tawar (10)|Roti Tawar isi 10
Roti Tawar (8)|Roti Tawar isi 8
Santan Instan Rb|Santan Instan Rosebrand
Santan Kara (65ml)|Santan Instan Kara 65ml
Sun Kara (pouch)|Santan Sun Kara Pouch
Saori Tiram|Saos Tiram Saori
Saori Lada Hitam|Saos Lada Hitam Saori
Saori Teriyaki|Saos Teriyaki Saori
Saos Bolognese MC Lewis|Saos Bolognese McLewis
Saos Bulgogi (jirigen)|Saos Bulgogi Jirigen
Saos Cabai Delmonte (jirigen)|Saos Cabai Delmonte Jirigen
Saos Delmonte Pedas (sac)|Saos Cabai Delmonte Sachet
Saos Cabai Delmonte dus|Saos Cabai Delmonte (dus)
Saos cabai sachet ketchup|Saos Cabai Ketchup Sachet
Saos Cabai Sachet mc lewis (dus)|Saos Cabai McLewis Sachet
Saos Tomat Delmonte (jrigen)|Saos Tomat Delmonte Jirigen
Saos Tomat MC Lewis|Saos Tomat McLewis
Saos Tomat Mc Lewis (sac)|Saos Tomat McLewis Sachet
Saos Tomat Mc Lewis (sac dus)|Saos Tomat McLewis Sachet (dus)
Sasa 250gr|Micin Sasa 250gr
Micin (100gr)|Micin 100gr
SKM coklat|Susu Kental Manis (SKM) Coklat
SKM Putih|Susu Kental Manis (SKM) Putih
SKM Daily Champ|Susu Kental Manis (SKM) Dairy Champ
Sohun Cina|Soun Cina
Soun RRT 500gram|Soun RRT 500gr
Sunny Home Kembang Tahu (50)|Kembang Tahu Sunny Home isi 50
Sunlight 400ml|Sabun Cuci Sunlight 400ml
Sanqua|Air Mineral Sanqua
Susu clevo full cream|Susu Clevo
Susu UHT Diamond (1l)|Susu Diamond 1 liter
Susu UHT Greenfield (dus)|Susu Greenfield UHT
Susu Indomiik (125ml)|Susu Indomilk 125ml
Susu Indomiik 115ml|Susu Indomilk 115ml
Susu UHT Indomilk (1l)|Susu Indomilk 1 liter
Susu UHT Indomilk (950ml)|Susu Indomilk 950ml
Susu Milk Life (dus)|Susu Milk Life Kecil
Susu Omela|Susu Omela (dus)
Susu Sekolah Ultra 125ml|Susu Ultra Sekolah 125ml
Susu UHT Ultra (1l)|Susu Ultra 1 liter
Susu Ultra Jaya (250ml)|Susu Ultra 250ml
Ultra Kacang Ijo 250 ml|Susu Ultra Kacang Ijo 250ml
Ultra Sari Kacang ijo|Susu Ultra Sari Kacang Ijo
Syrup Jagung|Sirup Jagung
Syrup Marjan Ijo|Sirup Marjan Ijo
Tahu Bakso (goreng)|Tahu Bakso Goreng
Tapioka Gunung (500gram)|Tepung Tapioka Gunung 500gr
Tepung Tapioka (sak)|Tepung Tapioka
Tepung Cakra|Tepung Terigu Cakra
Tepung Cakra Kemasan|Tepung Terigu Cakra Kemasan
Tepung Segitiga Kemasan|Tepung Terigu Segitiga
Tepung Kunci Biru (1kg)|Tepung Terigu Kunci Biru 1kg
Tepung Sajiku 900gr|Tepung Bumbu Sajiku 900gr
Tepung Kobe|Tepung Bumbu Kobe
Trasi abc|Terasi ABC
Trasi|Terasi Bungkus
Tray telur|Tray Telur
Wijen butir|Wijen Putih
Whip Cream Haan 400gram|Whip Cream Haan 400gr
Yogurt Biokul 1000gram|Yogurt Biokul 1kg
Thinwall Bulat 1000 ml|Thinwall Bulat 1000ml
Gula palm|Gula Palm
Wijen Hitam Butir (250gr)|Wijen Hitam Butir 250gr
Vanili bubuk|Vanili Bubuk
Kacang Telur (30gr)|Kacang Telur 30gr
Kecap Bango (1,5l)|Kecap Bango 1,5 liter
Pisang ambon|Pisang Ambon
Kecap Asin (131ml)|Kecap Asin 131ml
Ayam sayap|Ayam Sayap
Saos Gochujang (500gr)|Saos Gochujang 500gr
Kacang Telur (40gr)|Kacang Telur 40gr
Labu siam|Labu Siam
Oregano Kupu (64gr)|Oregano Kupu 64gr
Tomato Paste Delmonte (200gr)|Tomato Paste Delmonte 200gr
Kecap ABC (700ml)|Kecap ABC 700ml
Oregano kupu 42 gram|Oregano Kupu 42gr
Plastik Segitiga kecil|Plastik Segitiga Kecil
Hana Katsuo Gold (200gr)|Hana Katsuo Gold 200gr
Bakso ayam|Bakso Ayam
Kecap asin finna|Kecap Asin Finna
Kacang Koro (30gr)|Kacang Koro 30gr
Aluminium foil OX 100|Aluminium Foil OX 100
Kecap ABC (525gr)|Kecap ABC 525gr
Susu Frisian Flag (946ml)|Susu Frisian Flag 946ml
Chicken powder|Chicken Powder
Stik es krim|Stik Es Krim
Kacang Polong (30gr)|Kacang Polong 30gr
Margarin (250gr)|Margarin 250gr
Kacang Koro (40gr)|Kacang Koro 40gr
Saos tomat ABC|Saos Tomat ABC
Ajinomoto ayam|Ajinomoto Ayam
Cuka (80ml)|Cuka 80ml
Pisang ambon ijo|Pisang Ambon Ijo
Nutrijell plain 15gr|Nutrijell Plain 15gr
Nori Tabur (100gr)|Nori Tabur 100gr
Keju Spready (150gr)|Keju Spready 150gr
Baking Powder kupu 45gr|Baking Powder Kupu 45gr
Parsley (19gr)|Parsley 19gr
Keju parmesan|Keju Parmesan
Slada hidroponik|Slada Hidroponik
Tepung Panir (450gr)|Tepung Panir 450gr
Ketumbar (100gr)|Ketumbar 100gr
Salam Koja Kering 5gram|Salam Koja Kering 5gr
Plastik gulung bima 5cm|Plastik Gulung Bima 5cm
Nutrijell Kelapa Muda (10gr)|Nutrijell Kelapa Muda 10gr
Lada Hitam bubuk|Lada Hitam Bubuk
Parsley Yutakachi (250 Gram)|Parsley Yutakachi 250gr
Parsley (9gr)|Parsley 9gr
Kecap Bango (700ml)|Kecap Bango 700ml
Bihun Tanam (320gr)|Bihun Tanam 320gr
Coklat Bubuk (40gr)|Coklat Bubuk 40gr
Cuka (210ml)|Cuka 210ml
Daun singkong|Daun Singkong
Kunyit bubuk|Kunyit Bubuk
Bunga Telang (50gr)|Bunga Telang 50gr
Kulit lumpia tip top|Kulit Lumpia Tip Top
Sambal bangkok finna|Sambal Bangkok Finna
Tepung Panir mix|Tepung Panir Mix
Kulit dimsum D9|Kulit Dimsum D9
Oregano (14gr)|Oregano 14gr
Slada bandung|Slada Bandung
Pewarna Makanan pandan|Pewarna Makanan Pandan
Selongsong sosis|Selongsong Sosis
Saos black mushroom 600ml|Saos Black Mushroom 600ml
Kacang Telur (20gr)|Kacang Telur 20gr
Pewarna makanan redbell|Pewarna Makanan Redbell
Cabe merah kering|Cabe Merah Kering
Tepung Beras Ketan Rosebrand (500gr)|Tepung Beras Ketan Rosebrand 500gr
Plastik OPP 12X12|Plastik OPP 12x12
Aluminium foil OX 250|Aluminium Foil OX 250
Tepung Sagu (500gr)|Tepung Sagu 500gr
Ampas parut|Ampas Parut
Kecap bango 950ml|Kecap Bango 950ml
Aluminium foil|Aluminium Foil
Roti tawar pandan|Roti Tawar Pandan
Fiber cream|Fiber Cream
Kecap Inggris (620ml)|Kecap Inggris 620ml
Kacang bawang|Kacang Bawang
Keju slice|Keju Slice
Tepung Beras Rosebrand (500gr)|Tepung Beras Rosebrand 500gr
Bawang merah|Bawang Merah$d$, E'\n')) l;
create table bak_satuan.t_satuan (barang text, unit text, isi numeric, harga numeric, dasar boolean);
insert into bak_satuan.t_satuan select split_part(l,'|',1), split_part(x,'=',1), split_part(split_part(x,'=',2),'@',1)::numeric, split_part(x,'@',2)::numeric, n = 1 from unnest(string_to_array($d$Agar-Agar Swallow|box=1@48000
Ajinomoto ayam|pcs=1@80000
Baking Powder|kg=1@28000,ons=0.1@5000
Bawang Bombay|kg=1@26000,sak=20@420000
Beras Putri Agri Wangi|kg=1@16000
Beras Rawon|kg=1@14500,sak=25@355000
Beras sak biru|kg=1@14500,sak=25@360000
Bihun Tanam|bal=1@68000
Bumbu kacang Sate Tdk Pdas|kg=1@60000,pcs=1@60000
Cabe Merah Tropong|kg=1@50000
Crumble Panir|kg=1@47000,sak=10@195000
Daging giling sapi|pcs=1@125000,kg=1@122000
Edamame Frozen|kg=1@34000,pcs=1@34000
Garam|kg=1@10000,bal=10@85000,pcs=0.25@2500
Garam daun|kg=1@10000,bal=10@85000,bks=0.25@2300,pcs=1@10000
Gula Jawa|kg=1@17500,bal=10@175000
Gula Pasir Rosebrand|kg=1@22000,sak=20@365000
Hatari|dus=1@97000
Jamur Enoki|kg=1@36000,pcs=0.1@3100
Kacang Bima|kg=1@60000,bal=3@156500
Kacang Koro|kg=1@38000,bal=3@105000
Kacang Polong|kg=1@40000,bal=3@105000
Kecap Indofood 725ml|pcs=1@21000
Kecap Inggris (195ml)|btl=1@22000,pcs=1@22000
Kecap Inggris (620ml)|btl=1@52000
Kecap Sedap|pouch=1@24000,kg=1@0
Kecap bango 950ml|pcs=1@29500,dus=6@190000
Keju Spread Prochiz|kg=1@65000,box=2@130000
Kerupuk Padi Kapas|pax=1@15000
Ketumbar Bubuk Desaku (100gr)|pcs=1@19500,kg=1@19500
Knorr Ayam|kg=1@97000,dus=6@576000,pcs=1@98000
Kulit Kembang Tahu|pax=1@20000
Lada bubuk|kg=1@110000,pcs=1@110000
MIx Vegetable 4 sayur|kg=1@27000,pcs=1@27000
Mie Sedap Kari|dus=1@114000
Minyak Goreng|liter=1@23000
Minyak Goreng Fortune|liter=1@22000,dus=12@254000
Minyak Goreng Kunci Emas|liter=1@22000,dus=12@250000,pcs=1@22000
Minyak Goreng Mitra|liter=1@21500,dus=12@252000
Minyak Goreng Rosebrand|liter=1@20000,dus=12@250000
Minyak Goreng Rosebrand (2l)|pcs=1@40000,liter=0.5@22000,dus=6@250000
Minyak Goreng Sunco|liter=1@0,dus=12@268000
Minyak Tropical|liter=1@23000,krat=12@264000,dus=12@264000
Minyak kita|liter=1@19750,dus=12@205000
Nori Bubuk|kg=1@482000
Nutrijel Strawberry 10gram|box=1@28800
Nutrijell plain 10gram|pcs=1@3500,box=12@42000
Panir Pelangi|kg=1@19000,sak=10@155000
Parsley (19gr)|btl=1@13500,pcs=1@18500,kg=1@16500
Roti Tawar Kupas|pcs=1@850,pax=10@8500
Saori Tiram|btl=1@55000,pcs=1@56000,dus=6@324000
Saos Cabai Delmonte (jirigen)|jirigen=1@110000,pcs=1@110000
Saos Cabai Delmonte 1kg|kg=1@24000,dus=10@240000,pcs=1@23000
Saos Delmonte Pedas (sac)|pax=1@8000,pak=1@7000,dus=20@135000
Saos Tomat Delmonte 1kg|kg=1@20000,dus=10@200000,pak=1@21000,pcs=1@20000
Saos Tomat Delmonte Sachet|pax=1@8000,dus=20@120000
Susu Evaporasi Tiga Sapi 500ml|pcs=1@19000,kg=1@19000
Susu Frisian Flag (110ml dus)|pcs=1@3300,dus=36@119000
Susu Indomiik 115ml|pcs=1@2700,dus=40@110000
Susu Milk Life (dus)|pcs=1@3425,dus=40@134500
Susu Sekolah Ultra 125ml|pcs=1@2700,dus=40@104000
Susu UHT Greenfield (dus)|pcs=1@3700,dus=40@142000
Susu UHT Kecil|pcs=1@3375,dus=40@132000
Susu UHT Ultra (1l)|pcs=1@21000,dus=12@240000
Susu Ultra 125ml|pcs=1@3400,dus=40@122000
Susu Ultra 200ml|pcs=1@4500,dus=24@134000
Susu Ultra Mimi 125ml|pcs=1@3500,dus=40@130000
Susu clevo full cream|pcs=1@3350,dus=40@135000
Telur Ayam|kg=1@23000,krat=10@206000,peti=10@213000
Tepung Beras Rosebrand|kg=1@19000,dus=10@179000
Tepung Maizena Rosebrand|kg=1@21000,dus=10@190000,bal=5@95000
Tepung Panir|kg=1@19000,sak=10@148000
Tepung Panir Bubble Crumb|kg=1@47500,sak=10@215000
Tepung Panir Putih|kg=1@18000,sak=10@200000
Tepung Panir mix|kg=1@17000,sak=10@148000
Tepung Segitiga Kemasan|kg=1@15000,dus=12@136000,sak=25@234000
Tepung Tapioka (sak)|kg=1@15000,sak=25@330000
Tepung Tapioka Rosebrand|kg=1@17000,dus=10@170000
Tepung Terigu Dahlia|kg=1@10000,sak=25@225000,pcs=1@9000
Terasi Tabita|pcs=1@3000
Totole 1kg|pcs=1@126000,dus=10@1270000
Totole 200gr|pcs=1@30000,dus=40@1350000
Totole 400gr|pcs=1@60000,dus=20@1260000
Trasi abc|pax=1@9000,renceng=1@8500$d$, E'\n')) l, unnest(string_to_array(split_part(l,'|',2), ',')) with ordinality y(x, n); -- yang pertama = satuan dasar
-- baris nota yang satuannya salah tulis (terlihat dari harganya): hanya isi satuannya yang dibetulkan
create table bak_satuan.t_baris (nomor text, barang text, unit text, harga numeric, isi numeric);
insert into bak_satuan.t_baris select split_part(l,'|',1), split_part(l,'|',2), split_part(l,'|',3), split_part(l,'|',4)::numeric, split_part(l,'|',5)::numeric from unnest(string_to_array($d$INV/2026/08/0013|Garam|bal|10000|1
INV/2026/08/0051|Garam|bal|10000|1
INV/2026/08/0064|Garam|pcs|10000|1
INV/2026/09/0050|Minyak Goreng Rosebrand (2l)|pcs|248000|6
INV/2026/09/0226|Garam|bal|10000|1
INV/2026/09/0264|Saos Tomat Delmonte 1kg|jirigen|95000|1
INV/2026/09/0275|Tepung Maizena Rosebrand|bal|10000|1
INV/2026/09/0276|Minyak Goreng Rosebrand (2l)|pcs|250000|6
INV/2026/09/0305|Susu Ultra Milk|pcs|125000|40
INV/2026/10/0006|Minyak Goreng Rosebrand|dus|25000|1
INV/2026/10/0014|Saos Tomat Delmonte 1kg|kg|200000|10
INV/2026/10/0058|Minyak Goreng Rosebrand|liter|250000|12
INV/2026/10/0124|Gula Jawa|kg|165000|10
INV/2026/10/0195|Garam|bal|10000|1
INV/2026/10/0206|Knorr Ayam|kg|576000|6
INV/2026/10/0233|Garam|bal|10000|1
INV/2026/11/0028|Minyak Goreng Rosebrand (2l)|pcs|248000|6
INV/2026/11/0039|Panir Pelangi|sak|19000|1
INV/2026/11/0070|Tepung Tapioka (sak)|sak|20000|1
INV/2026/11/0076|Minyak Sunco 2liter|liter|266000|12
INV/2026/11/0093|Minyak Goreng Rosebrand (2l)|pcs|248000|6
INV/2026/11/0096|Minyak Goreng Rosebrand (2l)|pcs|248000|6
INV/2026/11/0102|Minyak Goreng Rosebrand (2l)|pcs|247000|6
INV/2026/11/0105|Tepung Tapioka (sak)|sak|19000|1
INV/2026/11/0106|Minyak Goreng Rosebrand (2l)|pcs|248000|6
INV/2026/11/0118|Tepung Tapioka (sak)|sak|21000|1
INV/2026/11/0183|Garam|bal|10000|1
INV/2026/11/0196|Garam|bal|10000|1
INV/2026/11/0199|Panir Pelangi|sak|18000|1
INV/2026/11/0202|Panir Pelangi|sak|19000|1
INV/2026/11/0207|Minyak Goreng Rosebrand (2l)|pcs|250000|6
INV/2026/11/0223|Minyak Goreng Rosebrand (2l)|pcs|246500|6
INV/2026/11/0256|Panir Pelangi|sak|19000|1
INV/2026/11/0265|Garam|bal|10000|1
INV/2026/11/0278|Garam|bal|10000|1$d$, E'\n')) l;
create table bak_satuan.t_supplier (dari text, jadi text);
insert into bak_satuan.t_supplier values
  ('Tepung', 'Stok Awal'),
  ('Fiber', 'Stok Awal'),
  ('Kecap Asin', 'Stok Awal'),
  ('Beras', 'Stok Awal'),
  ('Panir', 'Stok Awal'),
  ('Kacang', 'Stok Awal'),
  ('Keju', 'Stok Awal'),
  ('Lada', 'Stok Awal'),
  ('Kecap', 'Stok Awal'),
  ('Minyak', 'Stok Awal'),
  ('Kecap Inggris', 'Stok Awal'),
  ('Gula Pasir', 'Stok Awal'),
  ('Cuka', 'Stok Awal'),
  ('Nori', 'Stok Awal'),
  ('Bumbu Masak', 'Stok Awal'),
  ('Margarine', 'Stok Awal'),
  ('Wijen', 'Stok Awal'),
  ('Kecap Ikan', 'Stok Awal'),
  ('Mayo', 'Stok Awal'),
  ('Susu', 'Stok Awal'),
  ('Rita Desaku', 'Rita'),
  ('Rita Kupu', 'Rita');
-- (Perapian nama & penautan pelanggan sengaja tidak ditulis di sini karena repo ini publik; daftarnya ada di schema cadangan.)

-- Peta barang lama -> barang utama
create table bak_satuan.peta as
select p.id dari, coalesce(k.id, p.id) ke from products p
left join bak_satuan.t_gabung t on t.dari = p.name and p.active
left join products k on k.name = t.ke and k.active where p.active;
do $$ begin
  if (select count(*) from bak_satuan.peta) <> (select count(*) from products where active) then raise exception 'Peta barang ganda'; end if;
  if (select count(*) from bak_satuan.peta where dari <> ke) <> (select count(*) from bak_satuan.t_gabung) then raise exception 'Nama barang gabungan tidak cocok'; end if;
  if exists (select 1 from bak_satuan.t_nama t where (select count(*) from products p where p.active and p.name = t.dari) <> 1) then raise exception 'Nama lama tidak cocok'; end if;
  if exists (select 1 from bak_satuan.t_satuan t where (select count(*) from products p where p.active and p.name = t.barang) <> 1) then raise exception 'Barang satuan tidak cocok'; end if;
end $$;

-- 1. Isi satuan tiap baris nota / barang masuk
create table bak_satuan.isi_jual as
select i.id, i.sale_id, i.product_id, m.ke, i.warehouse_id, i.qty,
  case when b.isi is not null then b.isi else coalesce(s.isi, 1) end isi
from sale_items i join sales n on n.id = i.sale_id join bak_satuan.peta m on m.dari = i.product_id
join products lama on lama.id = i.product_id join products p on p.id = m.ke
left join bak_satuan.t_baris b on b.nomor = n.number and b.barang = lama.name and b.unit = i.unit and b.harga = i.price
left join bak_satuan.t_satuan s on s.barang = p.name and s.unit = i.unit
where i.active;
create table bak_satuan.isi_beli as
select i.id, i.purchase_id, i.product_id, m.ke, i.warehouse_id, i.qty,
  case when p.name = 'Minyak Goreng Kunci Emas' then 2 else coalesce(s.isi, 1) end isi  -- dibeli per pouch 2 liter
from purchase_items i join bak_satuan.peta m on m.dari = i.product_id join products p on p.id = m.ke
left join bak_satuan.t_satuan s on s.barang = p.name and s.unit = i.unit
where i.active;
do $$ begin
  if (select count(*) from bak_satuan.isi_jual) <> (select count(*) from sale_items where active) or (select count(distinct id) from bak_satuan.isi_jual) <> (select count(*) from bak_satuan.isi_jual) then raise exception 'Baris nota tidak lengkap'; end if;
  if (select count(*) from bak_satuan.isi_beli) <> (select count(*) from purchase_items where active) then raise exception 'Baris barang masuk tidak lengkap'; end if;
end $$;

update stock_movements s set qty_base = s.qty_base * j.isi, unit_price = s.unit_price / j.isi
from bak_satuan.isi_jual j where j.isi <> 1 and not s.void and s.type = 'sale' and s.ref_id = j.sale_id
  and s.product_id = j.product_id and s.warehouse_id = j.warehouse_id and s.qty_base = -j.qty;
update stock_movements s set qty_base = s.qty_base * j.isi, unit_cost = s.unit_cost / j.isi
from bak_satuan.isi_beli j where j.isi <> 1 and not s.void and s.type = 'purchase' and s.ref_id = j.purchase_id
  and s.product_id = j.product_id and s.warehouse_id = j.warehouse_id and s.qty_base = j.qty;
update sale_items i set factor = j.isi from bak_satuan.isi_jual j where j.id = i.id and i.factor <> j.isi;
update purchase_items i set factor = j.isi from bak_satuan.isi_beli j where j.id = i.id and i.factor <> j.isi;

-- 2. Pindahkan riwayat ke barang utama. Baris "jirigen" yang tercatat di Saos Tomat 1kg pindah ke barang jirigennya.
update sale_items i set product_id = m.ke from bak_satuan.peta m where m.dari = i.product_id and m.dari <> m.ke;
update purchase_items i set product_id = m.ke from bak_satuan.peta m where m.dari = i.product_id and m.dari <> m.ke;
update stock_movements i set product_id = m.ke from bak_satuan.peta m where m.dari = i.product_id and m.dari <> m.ke;
update delivery_note_items i set product_id = m.ke from bak_satuan.peta m where m.dari = i.product_id and m.dari <> m.ke;
create table bak_satuan.jirigen as
select i.id, i.sale_id, i.qty, p.id lama, k.id ke from sale_items i join products p on p.id = i.product_id and p.name = 'Saos Tomat Delmonte 1kg' and p.active
join products k on k.name = 'Saos Tomat Delmonte (jrigen)' and k.active where i.unit = 'jirigen' and i.active;
update stock_movements s set product_id = j.ke from bak_satuan.jirigen j where s.ref_id = j.sale_id and s.type = 'sale' and s.product_id = j.lama and s.qty_base = -j.qty and not s.void;
update sale_items i set product_id = j.ke, cost_per_base = 0 from bak_satuan.jirigen j where j.id = i.id;

-- 3. HPP: nilai lama dibagi isi satuan dasarnya yang baru; barang yang punya harga beli dihitung ulang dari Barang Masuk
create table bak_satuan.dampak as
select p.id, p.base_unit lama, d.unit baru, coalesce(s.isi, 1) skala,
  exists (select 1 from stock_movements x where x.product_id = p.id and not x.void and x.type = 'purchase' and x.unit_cost > 0) ada_beli
from products p join bak_satuan.t_satuan d on d.barang = p.name and d.dasar left join bak_satuan.t_satuan s on s.barang = p.name and s.unit = p.base_unit
where p.active;
update sale_items i set cost_per_base = 0 from bak_satuan.dampak d where d.id = i.product_id and d.ada_beli and i.active;
update sale_items i set cost_per_base = round(i.cost_per_base / d.skala, 4) from bak_satuan.dampak d where d.id = i.product_id and not d.ada_beli and d.skala <> 1 and i.cost_per_base > 0;
update products p set avg_cost = round(p.avg_cost / d.skala, 4), base_unit = d.baru from bak_satuan.dampak d where d.id = p.id;
-- HPP Susu Ultra 125ml berasal dari Barang Masuk yang sudah dibatalkan dan jelas keliru: dikosongkan
update products set avg_cost = 0 where active and name = 'Susu Ultra 125ml';

-- 4. Satuan & harga jual. Satuan salah tulis dititipkan ke barang nonaktif (tidak dihapus)
update product_units u set product_id = x.id
from products p, products x
where x.active and x.name = case u.unit when 'pcs' then 'SAS' else 'ya' end and p.id = u.product_id and p.active and (p.name, u.unit) in (('Saos Tomat Delmonte 1kg', 'jirigen'), ('Minyak Goreng', 'dus'), ('Mie Sedap Kari', 'pcs'));
insert into product_units (product_id, unit, factor, price_retail, price_wholesale)
select p.id, t.unit, t.isi, t.harga, t.harga from bak_satuan.t_satuan t join products p on p.active and p.name = t.barang
on conflict (product_id, unit) do update set factor = excluded.factor, price_retail = excluded.price_retail, price_wholesale = excluded.price_wholesale
where (product_units.factor, product_units.price_wholesale) is distinct from (excluded.factor, excluded.price_wholesale);

-- 5. Barang dobel & catatan salah ketik dinonaktifkan, lalu nama baku
update products p set active = false, updated_at = now(),
  notes = concat_ws(' | ', nullif(p.notes, ''), 'Digabung ke "' || coalesce(n.jadi, t.ke) || '" (26 Des 2026)')
from bak_satuan.t_gabung t left join bak_satuan.t_nama n on n.dari = t.ke where p.active and p.name = t.dari;
update products set active = false, updated_at = now(), notes = concat_ws(' | ', nullif(notes, ''), 'Salah ketik, belum pernah dipakai (26 Des 2026)')
where active and name in ('gul', 'kiko', 'nutri', 'tere', 'ya', 'SAS') and not exists (select 1 from sale_items i where i.product_id = products.id);
update products p set name = t.jadi, updated_at = now() from bak_satuan.t_nama t join bak_satuan.products b on b.name = t.dari and b.active where p.id = b.id and p.active;

-- 6. Stok. Barang yang dihitung (ada Barang Masuk): stok sebelum hari hitung dinolkan. Lainnya: 0 sampai dihitung.
create table bak_satuan.t_hitung as
select product_id, min(date) tgl, bool_or(date = '2026-12-22') sisa from stock_movements where type = 'purchase' and not void group by 1;
do $$
declare r record;
begin
  for r in select x.warehouse_id, x.tgl, jsonb_agg(jsonb_build_object('product_id', x.product_id, 'qty', x.qty)) items from (
      select m.product_id, m.warehouse_id, (h.tgl - 1) tgl, -sum(m.qty_base) qty from stock_movements m join bak_satuan.t_hitung h using (product_id)
      where not m.void and not h.sisa and m.date < h.tgl group by 1, 2, 3
      union all
      select m.product_id, m.warehouse_id, date '2026-12-26', -sum(m.qty_base) filter (where m.type <> 'purchase') from stock_movements m left join bak_satuan.t_hitung h using (product_id)
      where not m.void and (h.product_id is null or h.sisa) group by 1, 2) x
    where x.qty <> 0 group by 1, 2 loop
    perform save_adjustment(jsonb_build_object('type', 'adjust', 'date', r.tgl, 'warehouse_id', r.warehouse_id, 'items', r.items,
      'notes', 'Penyesuaian stok awal: mengikuti hitungan 20 Des 2026'));
  end loop;
  perform recompute_avg_cost(product_id) from bak_satuan.t_hitung;
end $$;
update sales s set cogs = x.c from (select i.sale_id, round(sum(i.qty * i.factor * i.cost_per_base), 2) c from sale_items i where i.active group by 1) x
where x.sale_id = s.id and x.c <> s.cogs and exists (select 1 from sale_items i join bak_satuan.sale_items b using (id) where i.sale_id = s.id and (i.factor, i.cost_per_base) is distinct from (b.factor, b.cost_per_base));

-- 7. Supplier: jenis barang bukan nama supplier
insert into suppliers (name, notes) values ('Stok Awal', 'Hitungan stok awal 20 Des 2026, bukan pembelian'), ('Rita', null);
update purchases b set supplier_id = k.id, supplier_name = k.name
from bak_satuan.t_supplier t join suppliers l on l.name = t.dari join suppliers k on k.name = t.jadi where b.supplier_id = l.id;
update suppliers s set active = false, notes = concat_ws(' | ', nullif(s.notes, ''), 'Diganti "' || t.jadi || '" (26 Des 2026)') from bak_satuan.t_supplier t where s.name = t.dari;
update suppliers set active = false, notes = concat_ws(' | ', nullif(notes, ''), 'Jenis barang/merek, belum pernah dipakai (26 Des 2026)')
where name in ('Kupu', 'Desaku', 'Gula Jawa') and not exists (select 1 from purchases b where b.supplier_id = suppliers.id);

-- (Perapian nama & penautan pelanggan sengaja tidak ditulis di sini karena repo ini publik; daftarnya ada di schema cadangan.)

-- 9. Pengaman: satu saja tidak cocok, semuanya dibatalkan
do $$
begin
  if exists (select 1 from sales s full join bak_satuan.sales b using (id) where (to_jsonb(s) - '{customer_id,cogs,updated_at}'::text[]) is distinct from (to_jsonb(b) - '{customer_id,cogs,updated_at}'::text[])) then raise exception 'Isi nota berubah'; end if;
  if exists (select 1 from sale_items s full join bak_satuan.sale_items b using (id) where (to_jsonb(s) - '{product_id,factor,cost_per_base}'::text[]) is distinct from (to_jsonb(b) - '{product_id,factor,cost_per_base}'::text[])) then raise exception 'Baris nota berubah'; end if;
  if exists (select 1 from purchases s full join bak_satuan.purchases b using (id) where (to_jsonb(s) - '{supplier_id,supplier_name}'::text[]) is distinct from (to_jsonb(b) - '{supplier_id,supplier_name}'::text[])) then raise exception 'Barang masuk berubah'; end if;
  if exists (select 1 from purchase_items s full join bak_satuan.purchase_items b using (id) where (to_jsonb(s) - '{product_id,factor}'::text[]) is distinct from (to_jsonb(b) - '{product_id,factor}'::text[])) then raise exception 'Baris barang masuk berubah'; end if;
  if exists (select 1 from bak_satuan.stock_movements b left join stock_movements s using (id) where s.id is null or s.void <> b.void or s.date <> b.date or s.warehouse_id <> b.warehouse_id or s.type <> b.type or s.ref_id is distinct from b.ref_id) then raise exception 'Mutasi stok berubah'; end if;
  if exists (select 1 from bak_satuan.isi_jual j join sale_items i using (id) where exists (select 1 from bak_satuan.stock_movements b where b.ref_id = j.sale_id and not b.void)
     and not exists (select 1 from stock_movements s where s.ref_id = i.sale_id and s.product_id = i.product_id and not s.void and s.qty_base = -i.qty * i.factor)) then raise exception 'Mutasi jual tidak cocok'; end if;
  if exists (select 1 from purchase_items i where i.active and not exists (select 1 from stock_movements s where s.ref_id = i.purchase_id and s.product_id = i.product_id and not s.void and s.qty_base = i.qty * i.factor)) then raise exception 'Mutasi masuk tidak cocok'; end if;
  if exists (select 1 from stock_movements where not void group by product_id, warehouse_id having sum(qty_base) < 0) then raise exception 'Masih ada stok minus'; end if;
  if exists (select 1 from products p where p.active and not exists (select 1 from product_units u where u.product_id = p.id and u.unit = p.base_unit and u.factor = 1)) then raise exception 'Satuan dasar tidak ada'; end if;
  if exists (select 1 from products p join sale_items i on i.product_id = p.id where not p.active and i.active) then raise exception 'Masih ada nota di barang nonaktif'; end if;
  if exists (select 1 from products where active group by lower(btrim(name)) having count(*) > 1) then raise exception 'Nama barang aktif kembar'; end if;
  if exists (select 1 from customers where active group by lower(btrim(name)) having count(*) > 1) then raise exception 'Nama pelanggan aktif kembar'; end if;
  if exists (select 1 from sales where customer_id is null and status = 'aktif') then raise exception 'Masih ada nota tanpa pelanggan'; end if;
end $$;
