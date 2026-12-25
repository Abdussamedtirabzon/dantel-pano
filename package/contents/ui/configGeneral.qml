import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQC
KCM.SimpleKCM {
id: page
property alias cfg_onTop: topBox.checked
property alias cfg_bandHeight: bandBox.value
property alias cfg_topOpacity: opBox.value
property alias cfg_topOffset: offBox.value
property alias cfg_followClip: clipBox.checked
property string cfg_fontFamily
property alias cfg_model: modelBox.currentIndex
property alias cfg_motif: motifBox.currentIndex
property alias cfg_mesh: meshBox.currentIndex
property alias cfg_laceColor: laceColorBtn.color
property alias cfg_cell: cellBox.value
property alias cfg_extent: extentBox.value
property alias cfg_thread: threadBox.value
property alias cfg_panoMode: panoModeBox.currentIndex
property alias cfg_message: msg.text
property alias cfg_fontSize: fontSizeBox.value
property alias cfg_textColor: textColorBtn.color
property alias cfg_image: img.text
property alias cfg_frame: frameBox.checked
property alias cfg_panoWidth: panoWidthBox.value
property alias cfg_cardY: panoYBox.value
FileDialog { id: dlg; nameFilters: ["Resimler (*.png *.jpg *.jpeg *.svg *.webp)"]; onAccepted: img.text = selectedFile.toString() }
Kirigami.FormLayout {
QQC2.ComboBox { id: modelBox; Kirigami.FormData.label: "Dantel modeli:"; model: ["Köşelerden üçgen","Düz farbala","Dalgalı perde","Ortada sarkan üçgen","Sivri uçlu"] }
QQC2.ComboBox { id: motifBox; Kirigami.FormData.label: "Desen:"; model: ["Çiçek","Yıldız","Örümcek çarkı","Kalp","Sade tül"] }
QQC2.ComboBox { id: meshBox; Kirigami.FormData.label: "Ağ örgüsü:"; model: ["Baklava","Fileto (kare)","Petek"] }
KQC.ColorButton { id: laceColorBtn; Kirigami.FormData.label: "Dantel rengi:" }
QQC2.SpinBox { id: cellBox; Kirigami.FormData.label: "Motif boyu:"; from: 12; to: 60 }
QQC2.SpinBox { id: extentBox; Kirigami.FormData.label: "Uzanma (%):"; from: 20; to: 100 }
QQC2.SpinBox { id: threadBox; Kirigami.FormData.label: "İplik kalınlığı:"; from: 5; to: 40 }
QQC2.ComboBox { id: panoModeBox; Kirigami.FormData.label: "Kendi içeriğim:"; model: ["Yok","Yazı","Resim","Resim ve yazı"] }
QQC2.TextField { id: msg; Kirigami.FormData.label: "Yazı:" }
QQC2.ComboBox { Kirigami.FormData.label: "Yazı tipi:"; model: Qt.fontFamilies(); currentIndex: model.indexOf(page.cfg_fontFamily); onActivated: page.cfg_fontFamily = currentText }
QQC2.SpinBox { id: fontSizeBox; Kirigami.FormData.label: "Yazı boyu:"; from: 10; to: 200 }
KQC.ColorButton { id: textColorBtn; Kirigami.FormData.label: "Yazı rengi:" }
QQC2.TextField { id: img; Kirigami.FormData.label: "Resim dosyası:" }
QQC2.Button { text: "Resim seç"; icon.name: "document-open"; onClicked: dlg.open() }
QQC2.CheckBox { id: clipBox; text: "Kopyaladıklarımı panoda göster" }
QQC2.CheckBox { id: topBox; text: "Uygulamaların üstünde göster" }
QQC2.SpinBox { id: bandBox; Kirigami.FormData.label: "Dantel yüksekliği (px):"; from: 120; to: 700; stepSize: 10 }
QQC2.SpinBox { id: opBox; Kirigami.FormData.label: "Üstteyken görünürlük (%):"; from: 20; to: 100; stepSize: 5 }
QQC2.SpinBox { id: offBox; Kirigami.FormData.label: "Üst boşluk (px):"; from: -60; to: 300 }
QQC2.CheckBox { id: frameBox; text: "Dantel pano çerçevesi" }
QQC2.SpinBox { id: panoWidthBox; Kirigami.FormData.label: "Pano genişliği (%):"; from: 10; to: 80 }
QQC2.SpinBox { id: panoYBox; Kirigami.FormData.label: "Kartların konumu (%):"; from: 0; to: 55 }
}
}
