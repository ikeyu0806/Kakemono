/// 二十四節気 and 七十二候 (略本暦), each numbered from 立春 = 0.
///
/// The colors and phrases are a first draft. Color values are common
/// approximations of the traditional colors; change them to taste.

public struct Sekki: Sendable, Equatable {
    public let name: String
    public let reading: String
}

public struct Ko: Sendable, Equatable {
    public let name: String
    public let reading: String
    public let colorName: String
    public let colorReading: String
    /// sRGB as 0xRRGGBB.
    public let hex: UInt32
    public let phrase: String
}

public enum KoTable {
    /// Longitude of the Sun where 立春 (index 0) begins.
    public static let firstLongitude = 315.0

    public static let sekki: [Sekki] = [
        Sekki(name: "立春", reading: "りっしゅん"),
        Sekki(name: "雨水", reading: "うすい"),
        Sekki(name: "啓蟄", reading: "けいちつ"),
        Sekki(name: "春分", reading: "しゅんぶん"),
        Sekki(name: "清明", reading: "せいめい"),
        Sekki(name: "穀雨", reading: "こくう"),
        Sekki(name: "立夏", reading: "りっか"),
        Sekki(name: "小満", reading: "しょうまん"),
        Sekki(name: "芒種", reading: "ぼうしゅ"),
        Sekki(name: "夏至", reading: "げし"),
        Sekki(name: "小暑", reading: "しょうしょ"),
        Sekki(name: "大暑", reading: "たいしょ"),
        Sekki(name: "立秋", reading: "りっしゅう"),
        Sekki(name: "処暑", reading: "しょしょ"),
        Sekki(name: "白露", reading: "はくろ"),
        Sekki(name: "秋分", reading: "しゅうぶん"),
        Sekki(name: "寒露", reading: "かんろ"),
        Sekki(name: "霜降", reading: "そうこう"),
        Sekki(name: "立冬", reading: "りっとう"),
        Sekki(name: "小雪", reading: "しょうせつ"),
        Sekki(name: "大雪", reading: "たいせつ"),
        Sekki(name: "冬至", reading: "とうじ"),
        Sekki(name: "小寒", reading: "しょうかん"),
        Sekki(name: "大寒", reading: "だいかん"),
    ]

    public static let ko: [Ko] = [
        // 立春
        Ko(name: "東風解凍", reading: "はるかぜこおりをとく", colorName: "白藍", colorReading: "しらあい", hex: 0xC1E4E9, phrase: "春の風が、張りつめた氷をゆるめはじめる。"),
        Ko(name: "黄鶯睍睆", reading: "うぐいすなく", colorName: "鶯色", colorReading: "うぐいすいろ", hex: 0x928C36, phrase: "山里で、鶯がたどたどしく鳴きはじめる。"),
        Ko(name: "魚上氷", reading: "うおこおりをいずる", colorName: "青白橡", colorReading: "あおしろつるばみ", hex: 0x9BA88D, phrase: "割れた氷の間から、魚が跳ねあがる。"),
        // 雨水
        Ko(name: "土脉潤起", reading: "つちのしょううるおいおこる", colorName: "柳染", colorReading: "やなぎぞめ", hex: 0x93B881, phrase: "雪が雨に変わり、土がしっとりと潤う。"),
        Ko(name: "霞始靆", reading: "かすみはじめてたなびく", colorName: "白緑", colorReading: "びゃくろく", hex: 0xD6E9CA, phrase: "遠くの山に、霞がうすくたなびく。"),
        Ko(name: "草木萌動", reading: "そうもくめばえいずる", colorName: "萌黄", colorReading: "もえぎ", hex: 0xAACF53, phrase: "草木の芽が、そっと顔を出す。"),
        // 啓蟄
        Ko(name: "蟄虫啓戸", reading: "すごもりむしとをひらく", colorName: "苗色", colorReading: "なえいろ", hex: 0xB0CA71, phrase: "土の中の虫たちが、戸をひらいて出てくる。"),
        Ko(name: "桃始笑", reading: "ももはじめてさく", colorName: "桃色", colorReading: "ももいろ", hex: 0xF09199, phrase: "桃のつぼみがほころび、花が笑う。"),
        Ko(name: "菜虫化蝶", reading: "なむしちょうとなる", colorName: "菜の花色", colorReading: "なのはないろ", hex: 0xFFEC47, phrase: "青虫が羽化して、紋白蝶になる。"),
        // 春分
        Ko(name: "雀始巣", reading: "すずめはじめてすくう", colorName: "雀茶", colorReading: "すずめちゃ", hex: 0xAA4F37, phrase: "雀が枯れ草を運び、巣をつくりはじめる。"),
        Ko(name: "桜始開", reading: "さくらはじめてひらく", colorName: "桜色", colorReading: "さくらいろ", hex: 0xF2C9CF, phrase: "桜の花が咲きはじめる。"),
        Ko(name: "雷乃発声", reading: "かみなりすなわちこえをはっす", colorName: "藤鼠", colorReading: "ふじねず", hex: 0xA6A5C4, phrase: "遠くで春の雷が鳴りはじめる。"),
        // 清明
        Ko(name: "玄鳥至", reading: "つばめきたる", colorName: "瑠璃紺", colorReading: "るりこん", hex: 0x19448E, phrase: "南の国から、燕が渡ってくる。"),
        Ko(name: "鴻雁北", reading: "こうがんかえる", colorName: "空色", colorReading: "そらいろ", hex: 0xA0D8EF, phrase: "雁が列をつくり、北へ帰っていく。"),
        Ko(name: "虹始見", reading: "にじはじめてあらわる", colorName: "若竹色", colorReading: "わかたけいろ", hex: 0x68BE8D, phrase: "雨上がりの空に、虹が見えはじめる。"),
        // 穀雨
        Ko(name: "葭始生", reading: "あしはじめてしょうず", colorName: "若草色", colorReading: "わかくさいろ", hex: 0xC3D825, phrase: "水辺の葦が芽吹きはじめる。"),
        Ko(name: "霜止出苗", reading: "しもやんでなえいずる", colorName: "若苗色", colorReading: "わかなえいろ", hex: 0xC7DC68, phrase: "霜が終わり、苗代で稲の苗が育つ。"),
        Ko(name: "牡丹華", reading: "ぼたんはなさく", colorName: "牡丹色", colorReading: "ぼたんいろ", hex: 0xE7609E, phrase: "牡丹が大きな花をひらく。"),
        // 立夏
        Ko(name: "蛙始鳴", reading: "かわずはじめてなく", colorName: "若葉色", colorReading: "わかばいろ", hex: 0xB9D08B, phrase: "田んぼで蛙が鳴きはじめる。"),
        Ko(name: "蚯蚓出", reading: "みみずいずる", colorName: "黄土色", colorReading: "おうどいろ", hex: 0xC39143, phrase: "みみずが土の中から這い出てくる。"),
        Ko(name: "竹笋生", reading: "たけのこしょうず", colorName: "青竹色", colorReading: "あおたけいろ", hex: 0x7EBEA5, phrase: "筍がにょきにょきと伸びる。"),
        // 小満
        Ko(name: "蚕起食桑", reading: "かいこおきてくわをはむ", colorName: "桑染", colorReading: "くわぞめ", hex: 0xB79B5B, phrase: "蚕が目を覚まし、桑の葉を食べはじめる。"),
        Ko(name: "紅花栄", reading: "べにばなさかう", colorName: "紅色", colorReading: "べにいろ", hex: 0xD7003A, phrase: "紅花が一面に咲きほこる。"),
        Ko(name: "麦秋至", reading: "むぎのときいたる", colorName: "麦藁色", colorReading: "むぎわらいろ", hex: 0xE6C77A, phrase: "麦が熟して、黄金色の秋を迎える。"),
        // 芒種
        Ko(name: "蟷螂生", reading: "かまきりしょうず", colorName: "草色", colorReading: "くさいろ", hex: 0x7B8D42, phrase: "かまきりが卵からかえる。"),
        Ko(name: "腐草為螢", reading: "くされたるくさほたるとなる", colorName: "鶸萌黄", colorReading: "ひわもえぎ", hex: 0x82AE46, phrase: "草のかげから、蛍が光りはじめる。"),
        Ko(name: "梅子黄", reading: "うめのみきばむ", colorName: "刈安色", colorReading: "かりやすいろ", hex: 0xF5E56B, phrase: "梅の実が黄色く色づく。"),
        // 夏至
        Ko(name: "乃東枯", reading: "なつかれくさかるる", colorName: "桔梗色", colorReading: "ききょういろ", hex: 0x5654A2, phrase: "夏枯草の花穂が枯れていく。"),
        Ko(name: "菖蒲華", reading: "あやめはなさく", colorName: "菖蒲色", colorReading: "あやめいろ", hex: 0xCC7EB1, phrase: "あやめの花が咲く。"),
        Ko(name: "半夏生", reading: "はんげしょうず", colorName: "青磁色", colorReading: "せいじいろ", hex: 0x7EBEAB, phrase: "半夏（からすびしゃく）が生えはじめる。"),
        // 小暑
        Ko(name: "温風至", reading: "あつかぜいたる", colorName: "黄朽葉", colorReading: "きくちば", hex: 0xD3A243, phrase: "熱をおびた風が吹いてくる。"),
        Ko(name: "蓮始開", reading: "はすはじめてひらく", colorName: "鴇色", colorReading: "ときいろ", hex: 0xF4B3C2, phrase: "蓮の花がひらきはじめる。"),
        Ko(name: "鷹乃学習", reading: "たかすなわちわざをならう", colorName: "鳶色", colorReading: "とびいろ", hex: 0x95483F, phrase: "鷹のひなが、飛ぶことを覚える。"),
        // 大暑
        Ko(name: "桐始結花", reading: "きりはじめてはなをむすぶ", colorName: "藤色", colorReading: "ふじいろ", hex: 0xBBBCDE, phrase: "桐の花が、実をむすびはじめる。"),
        Ko(name: "土潤溽暑", reading: "つちうるおうてむしあつし", colorName: "深緑", colorReading: "ふかみどり", hex: 0x00552E, phrase: "土がじっとりとして、蒸し暑い。"),
        Ko(name: "大雨時行", reading: "たいうときどきふる", colorName: "縹色", colorReading: "はなだいろ", hex: 0x2792C3, phrase: "ときおり夕立が激しく降る。"),
        // 立秋
        Ko(name: "涼風至", reading: "すずかぜいたる", colorName: "水色", colorReading: "みずいろ", hex: 0xBCE2E8, phrase: "涼しい風が吹きはじめる。"),
        Ko(name: "寒蝉鳴", reading: "ひぐらしなく", colorName: "鶸茶", colorReading: "ひわちゃ", hex: 0x8F8667, phrase: "ひぐらしが、カナカナと鳴く。"),
        Ko(name: "蒙霧升降", reading: "ふかききりまとう", colorName: "青鈍", colorReading: "あおにび", hex: 0x4F6767, phrase: "深い霧が立ちこめる。"),
        // 処暑
        Ko(name: "綿柎開", reading: "わたのはなしべひらく", colorName: "練色", colorReading: "ねりいろ", hex: 0xEDE4CD, phrase: "綿の実を包むがくがひらく。"),
        Ko(name: "天地始粛", reading: "てんちはじめてさむし", colorName: "錆浅葱", colorReading: "さびあさぎ", hex: 0x5C9291, phrase: "ようやく暑さがしずまる。"),
        Ko(name: "禾乃登", reading: "こくものすなわちみのる", colorName: "黄金色", colorReading: "こがねいろ", hex: 0xE6B422, phrase: "稲が実り、穂を垂れる。"),
        // 白露
        Ko(name: "草露白", reading: "くさのつゆしろし", colorName: "白群", colorReading: "びゃくぐん", hex: 0x83CCD2, phrase: "草に降りた露が白く光る。"),
        Ko(name: "鶺鴒鳴", reading: "せきれいなく", colorName: "利休鼠", colorReading: "りきゅうねずみ", hex: 0x888E7E, phrase: "せきれいが鳴きはじめる。"),
        Ko(name: "玄鳥去", reading: "つばめさる", colorName: "紺青", colorReading: "こんじょう", hex: 0x192F60, phrase: "燕が南へ帰っていく。"),
        // 秋分
        Ko(name: "雷乃収声", reading: "かみなりすなわちこえをおさむ", colorName: "藍鼠", colorReading: "あいねず", hex: 0x6C848D, phrase: "雷が鳴りをひそめる。"),
        Ko(name: "蟄虫坏戸", reading: "むしかくれてとをふさぐ", colorName: "朽葉色", colorReading: "くちばいろ", hex: 0x917347, phrase: "虫が土にもぐり、戸をふさぐ。"),
        Ko(name: "水始涸", reading: "みずはじめてかるる", colorName: "枯色", colorReading: "かれいろ", hex: 0xE0C38C, phrase: "田の水を落とし、稲刈りに備える。"),
        // 寒露
        Ko(name: "鴻雁来", reading: "こうがんきたる", colorName: "胡桃色", colorReading: "くるみいろ", hex: 0xA86F4C, phrase: "雁が北から渡ってくる。"),
        Ko(name: "菊花開", reading: "きくのはなひらく", colorName: "山吹色", colorReading: "やまぶきいろ", hex: 0xF8B500, phrase: "菊の花がひらく。"),
        Ko(name: "蟋蟀在戸", reading: "きりぎりすとにあり", colorName: "煤竹色", colorReading: "すすたけいろ", hex: 0x6F514C, phrase: "戸口で、こおろぎが鳴く。"),
        // 霜降
        Ko(name: "霜始降", reading: "しもはじめてふる", colorName: "銀鼠", colorReading: "ぎんねず", hex: 0xAFAFB0, phrase: "霜がおりはじめる。"),
        Ko(name: "霎時施", reading: "こさめときどきふる", colorName: "鳩羽鼠", colorReading: "はとばねずみ", hex: 0x9E8B8E, phrase: "ぱらぱらと時雨が降る。"),
        Ko(name: "楓蔦黄", reading: "もみじつたきばむ", colorName: "赤朽葉", colorReading: "あかくちば", hex: 0xDB8449, phrase: "もみじや蔦が色づく。"),
        // 立冬
        Ko(name: "山茶始開", reading: "つばきはじめてひらく", colorName: "一斤染", colorReading: "いっこんぞめ", hex: 0xF5B1AA, phrase: "山茶花が咲きはじめる。"),
        Ko(name: "地始凍", reading: "ちはじめてこおる", colorName: "鉄色", colorReading: "てついろ", hex: 0x005243, phrase: "大地が凍りはじめる。"),
        Ko(name: "金盞香", reading: "きんせんかさく", colorName: "卵色", colorReading: "たまごいろ", hex: 0xFCD575, phrase: "水仙が咲き、よい香りがただよう。"),
        // 小雪
        Ko(name: "虹蔵不見", reading: "にじかくれてみえず", colorName: "薄墨色", colorReading: "うすずみいろ", hex: 0xA3A3A2, phrase: "虹を見かけなくなる。"),
        Ko(name: "朔風払葉", reading: "きたかぜこのはをはらう", colorName: "枯茶", colorReading: "からちゃ", hex: 0x8D6449, phrase: "北風が木の葉を払う。"),
        Ko(name: "橘始黄", reading: "たちばなはじめてきばむ", colorName: "蜜柑色", colorReading: "みかんいろ", hex: 0xF08300, phrase: "橘の実が黄色く色づく。"),
        // 大雪
        Ko(name: "閉塞成冬", reading: "そらさむくふゆとなる", colorName: "鉛色", colorReading: "なまりいろ", hex: 0x7B7C7D, phrase: "空が閉ざされ、冬になる。"),
        Ko(name: "熊蟄穴", reading: "くまあなにこもる", colorName: "焦茶", colorReading: "こげちゃ", hex: 0x6F4B3E, phrase: "熊が穴にこもり、冬ごもりする。"),
        Ko(name: "鱖魚群", reading: "さけのうおむらがる", colorName: "鮭色", colorReading: "さけいろ", hex: 0xF19072, phrase: "鮭が群れて川をのぼる。"),
        // 冬至
        Ko(name: "乃東生", reading: "なつかれくさしょうず", colorName: "紫苑色", colorReading: "しおんいろ", hex: 0x867BA9, phrase: "夏枯草が芽を出す。"),
        Ko(name: "麋角解", reading: "さわしかのつのおつる", colorName: "白茶", colorReading: "しらちゃ", hex: 0xDDBB99, phrase: "大鹿の角が落ちる。"),
        Ko(name: "雪下出麦", reading: "ゆきわたりてむぎのびる", colorName: "若緑", colorReading: "わかみどり", hex: 0x98D98E, phrase: "雪の下で、麦が芽を出す。"),
        // 小寒
        Ko(name: "芹乃栄", reading: "せりすなわちさかう", colorName: "千歳緑", colorReading: "ちとせみどり", hex: 0x316745, phrase: "芹がすくすくと育つ。"),
        Ko(name: "水泉動", reading: "しみずあたたかをふくむ", colorName: "瓶覗", colorReading: "かめのぞき", hex: 0xA2D7DD, phrase: "地中で凍っていた泉が動きはじめる。"),
        Ko(name: "雉始雊", reading: "きじはじめてなく", colorName: "緋色", colorReading: "ひいろ", hex: 0xD3381C, phrase: "雉が鳴きはじめる。"),
        // 大寒
        Ko(name: "款冬華", reading: "ふきのはなさく", colorName: "浅緑", colorReading: "あさみどり", hex: 0x88CB7F, phrase: "蕗の薹がつぼみを出す。"),
        Ko(name: "水沢腹堅", reading: "さわみずこおりつめる", colorName: "月白", colorReading: "げっぱく", hex: 0xEAF4FC, phrase: "沢に厚い氷がはる。"),
        Ko(name: "鶏始乳", reading: "にわとりはじめてとやにつく", colorName: "鳥の子色", colorReading: "とりのこいろ", hex: 0xFFF1CF, phrase: "鶏が卵を産みはじめる。"),
    ]
}
