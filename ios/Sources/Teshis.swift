import Foundation
import Vision
import CoreML
import UIKit

struct Bulgu: Identifiable {
    let id = UUID()
    let sinif: String
    let guven: Double
    let kutu: CGRect // normalize (0-1), Vision koordinatı (sol-alt köken)

    var turkce: String { Teshis.turkceAd[sinif] ?? sinif }
    var hastalik: Bool { Teshis.hastalikli.contains(sinif) }
}

enum Teshis {
    static let turkceAd: [String: String] = [
        "Apple Scab Leaf": "Elma — karaleke",
        "Apple leaf": "Elma — sağlıklı yaprak",
        "Apple rust leaf": "Elma — pas hastalığı",
        "Bell_pepper leaf spot": "Biber — yaprak lekesi",
        "Bell_pepper leaf": "Biber — sağlıklı yaprak",
        "Blueberry leaf": "Yaban mersini — sağlıklı yaprak",
        "Cherry leaf": "Kiraz — sağlıklı yaprak",
        "Corn Gray leaf spot": "Mısır — gri yaprak lekesi",
        "Corn leaf blight": "Mısır — yaprak yanıklığı",
        "Corn rust leaf": "Mısır — pas hastalığı",
        "Peach leaf": "Şeftali — sağlıklı yaprak",
        "Potato leaf late blight": "Patates — mildiyö (geç yanıklık)",
        "Potato leaf": "Patates — sağlıklı yaprak",
        "Raspberry leaf": "Ahududu — sağlıklı yaprak",
        "Soyabean leaf": "Soya — sağlıklı yaprak",
        "Squash Powdery mildew leaf": "Kabak — külleme",
        "Strawberry leaf": "Çilek — sağlıklı yaprak",
        "Tomato Early blight leaf": "Domates — erken yanıklık",
        "Tomato Septoria leaf spot": "Domates — septoria yaprak lekesi",
        "Tomato leaf bacterial spot": "Domates — bakteriyel leke",
        "Tomato leaf late blight": "Domates — mildiyö (geç yanıklık)",
        "Tomato leaf mosaic virus": "Domates — mozaik virüsü",
        "Tomato leaf yellow virus": "Domates — sarı yaprak kıvırcıklık virüsü",
        "Tomato leaf": "Domates — sağlıklı yaprak",
        "Tomato mold leaf": "Domates — yaprak küfü",
        "grape leaf black rot": "Üzüm — siyah çürüklük",
        "grape leaf": "Üzüm — sağlıklı yaprak",
        // PlantWild sınıfları
        "apple black rot": "Elma — siyah çürüklük",
        "apple mosaic virus": "Elma — mozaik virüsü",
        "apple rust": "Elma — pas hastalığı",
        "apple scab": "Elma — karaleke",
        "bell pepper bacterial spot": "Biber — bakteriyel leke",
        "bell pepper blossom end rot": "Biber — çiçek burnu çürüklüğü",
        "bell pepper frogeye leaf spot": "Biber — kurbağa gözü yaprak lekesi",
        "bell pepper powdery mildew": "Biber — külleme",
        "cherry leaf spot": "Kiraz — yaprak lekesi",
        "cherry powdery mildew": "Kiraz — külleme",
        "citrus canker": "Turunçgil — kanser (uyuz)",
        "citrus greening disease": "Turunçgil — yeşillenme hastalığı (HLB)",
        "corn gray leaf spot": "Mısır — gri yaprak lekesi",
        "corn northern leaf blight": "Mısır — yaprak yanıklığı",
        "corn rust": "Mısır — pas",
        "corn smut": "Mısır — rastık",
        "cucumber angular leaf spot": "Salatalık — köşeli yaprak lekesi",
        "cucumber bacterial wilt": "Salatalık — bakteriyel solgunluk",
        "cucumber powdery mildew": "Salatalık — külleme",
        "grape black rot": "Üzüm — siyah çürüklük",
        "grape downy mildew": "Üzüm — mildiyö",
        "grape leaf spot": "Üzüm — yaprak lekesi",
        "grapevine leafroll disease": "Üzüm — kıvırcık yaprak virüsü",
        "peach anthracnose": "Şeftali — antraknoz",
        "peach brown rot": "Şeftali — monilya (kahverengi çürüklük)",
        "peach leaf curl": "Şeftali — yaprak kıvırcıklığı",
        "peach rust": "Şeftali — pas",
        "peach scab": "Şeftali — karaleke",
        "potato early blight": "Patates — erken yanıklık",
        "potato late blight": "Patates — mildiyö (geç yanıklık)",
        "squash powdery mildew": "Kabak — külleme",
        "strawberry anthracnose": "Çilek — antraknoz",
        "strawberry leaf scorch": "Çilek — yaprak yanıklığı",
        "tomato bacterial leaf spot": "Domates — bakteriyel leke",
        "tomato early blight": "Domates — erken yanıklık",
        "tomato late blight": "Domates — mildiyö (geç yanıklık)",
        "tomato leaf mold": "Domates — yaprak küfü",
        "tomato mosaic virus": "Domates — mozaik virüsü",
        "tomato septoria leaf spot": "Domates — septoria yaprak lekesi",
        "tomato yellow leaf curl virus": "Domates — sarı yaprak kıvırcıklık virüsü",
        "wheat bacterial leaf streak (black chaff)": "Buğday — bakteriyel yaprak çizgisi",
        "wheat head scab": "Buğday — başak yanıklığı (fusarium)",
        "wheat leaf rust": "Buğday — kahverengi pas",
        "wheat loose smut": "Buğday — açık rastık",
        "wheat powdery mildew": "Buğday — külleme",
        "wheat septoria blotch": "Buğday — septoria yaprak lekesi",
        "wheat stem rust": "Buğday — kara pas (sap pası)",
        "wheat stripe rust": "Buğday — sarı pas",
        "zucchini bacterial wilt": "Kabak — bakteriyel solgunluk",
        "zucchini downy mildew": "Kabak — mildiyö",
        "zucchini powdery mildew": "Kabak — külleme",
        "zucchini yellow mosaic virus": "Kabak — sarı mozaik virüsü",
    ]

    static let hastalikli: Set<String> = [
        "Apple Scab Leaf", "Apple rust leaf", "Bell_pepper leaf spot",
        "Corn Gray leaf spot", "Corn leaf blight", "Corn rust leaf",
        "Potato leaf late blight", "Squash Powdery mildew leaf",
        "Tomato Early blight leaf", "Tomato Septoria leaf spot",
        "Tomato leaf bacterial spot", "Tomato leaf late blight",
        "Tomato leaf mosaic virus", "Tomato leaf yellow virus",
        "Tomato mold leaf", "grape leaf black rot",
        // PlantWild sınıfları — tümü hastalık
        "apple black rot", "apple mosaic virus", "apple rust", "apple scab",
        "bell pepper bacterial spot", "bell pepper blossom end rot",
        "bell pepper frogeye leaf spot", "bell pepper powdery mildew",
        "cherry leaf spot", "cherry powdery mildew",
        "citrus canker", "citrus greening disease",
        "corn gray leaf spot", "corn northern leaf blight", "corn rust", "corn smut",
        "cucumber angular leaf spot", "cucumber bacterial wilt", "cucumber powdery mildew",
        "grape black rot", "grape downy mildew", "grape leaf spot", "grapevine leafroll disease",
        "peach anthracnose", "peach brown rot", "peach leaf curl", "peach rust", "peach scab",
        "potato early blight", "potato late blight",
        "squash powdery mildew", "strawberry anthracnose", "strawberry leaf scorch",
        "tomato bacterial leaf spot", "tomato early blight", "tomato late blight",
        "tomato leaf mold", "tomato mosaic virus", "tomato septoria leaf spot",
        "tomato yellow leaf curl virus",
        "wheat bacterial leaf streak (black chaff)", "wheat head scab", "wheat leaf rust",
        "wheat loose smut", "wheat powdery mildew", "wheat septoria blotch",
        "wheat stem rust", "wheat stripe rust",
        "zucchini bacterial wilt", "zucchini downy mildew", "zucchini powdery mildew",
        "zucchini yellow mosaic virus",
    ]

    // İnsan kanıtı: belirgin yüz ya da güçlü "people/adult" sınıfı.
    // Bitki-kanıtı-zorunlu kapı bilinçli olarak KULLANILMADI: buğday/kahverengi doku
    // yakın çekimleri hem sınıflandırıcıda hem yeşillik testinde bitki kanıtı veremiyor.
    static func insanVarMi(_ goruntu: UIImage) -> Bool {
        guard let cg = goruntu.cgImage else { return false }
        let yuz = VNDetectFaceRectanglesRequest()
        let sinif = VNClassifyImageRequest()
        try? VNImageRequestHandler(cgImage: cg).perform([yuz, sinif])
        if (yuz.results ?? []).contains(where: { $0.boundingBox.width * $0.boundingBox.height > 0.015 }) {
            return true
        }
        return (sinif.results ?? []).contains {
            ($0.identifier == "people" || $0.identifier == "adult") && $0.confidence >= 0.7
        }
    }

    // Fotoğraf modele en-boy oranı KORUNARAK (letterbox) verilir: kare kalıba ezmek
    // benzer görünümlü hastalıkların karışmasına yol açar ve eğitimdeki ön işlemeyle
    // uyuşmaz. Kutular gri dolgu payı düşülerek orijinal görüntü koordinatına çevrilir.
    static func calistir(goruntu: UIImage) async throws -> [Bulgu] {
        let hedef: CGFloat = 640
        let gw = goruntu.size.width, gh = goruntu.size.height
        guard gw > 0, gh > 0 else { return [] }
        let olcek = min(hedef / gw, hedef / gh)
        let cw = gw * olcek, ch = gh * olcek
        let dx = (hedef - cw) / 2, dy = (hedef - ch) / 2

        let bicim = UIGraphicsImageRendererFormat()
        bicim.scale = 1
        let kare = UIGraphicsImageRenderer(size: CGSize(width: hedef, height: hedef), format: bicim)
            .image { ctx in
                UIColor(red: 114 / 255, green: 114 / 255, blue: 114 / 255, alpha: 1).setFill()
                ctx.fill(CGRect(x: 0, y: 0, width: hedef, height: hedef))
                // draw() görüntü yönünü (EXIF orientation) kendisi uygular
                goruntu.draw(in: CGRect(x: dx, y: dy, width: cw, height: ch))
            }
        guard let cg = kare.cgImage else { return [] }

        let config = MLModelConfiguration()
        guard let url = Bundle.main.url(forResource: "best", withExtension: "mlmodelc") else {
            throw NSError(domain: "Teshis", code: 1,
                          userInfo: [NSLocalizedDescriptionKey: "Model dosyası bulunamadı"])
        }
        let model = try MLModel(contentsOf: url, configuration: config)
        let vnModel = try VNCoreMLModel(for: model)
        let istek = VNCoreMLRequest(model: vnModel)
        istek.imageCropAndScaleOption = .scaleFill // görüntü zaten 640x640 kare

        let isleyici = VNImageRequestHandler(cgImage: cg)
        try isleyici.perform([istek])

        // Kutular kare (letterbox) uzayında normalize; dolgu payı düşülüp orijinale çevrilir.
        let cnx = dx / hedef, cny = dy / hedef
        let cnw = cw / hedef, cnh = ch / hedef
        guard let sonuclar = istek.results as? [VNRecognizedObjectObservation] else { return [] }
        return sonuclar.compactMap { g -> Bulgu? in
            guard let etiket = g.labels.first else { return nil }
            let b = g.boundingBox // Vision: sol-alt köken, dikey dolgu simetrik
            var x = (b.minX - cnx) / cnw, y = (b.minY - cny) / cnh
            var w = b.width / cnw, h = b.height / cnh
            if x < 0 { w += x; x = 0 }
            if y < 0 { h += y; y = 0 }
            w = min(w, 1 - x); h = min(h, 1 - y)
            guard w > 0.005, h > 0.005 else { return nil }
            return Bulgu(sinif: etiket.identifier,
                         guven: Double(etiket.confidence),
                         kutu: CGRect(x: x, y: y, width: w, height: h))
        }
        .filter { $0.guven >= 0.25 }
        .sorted { $0.guven > $1.guven }
    }

    private static func cgOrientation(_ o: UIImage.Orientation) -> CGImagePropertyOrientation {
        switch o {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case .upMirrored: return .upMirrored
        case .downMirrored: return .downMirrored
        case .leftMirrored: return .leftMirrored
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }
}
