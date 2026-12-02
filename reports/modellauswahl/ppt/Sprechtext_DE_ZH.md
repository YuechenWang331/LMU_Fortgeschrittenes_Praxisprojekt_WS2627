# Sprechtext Modellteil A1 · 讲稿（德语在上，中文在下）

Zu `A1_Modellfolien.html` (12 Folien, ca. 7,8 Minuten; Zeitrahmen 8 Minuten). 对应 `A1_Modellfolien.html`（12 页，约 7,8 分钟；模型部分时长 8 分钟）。德语稿与 `Sprechtext.md` 相同，中文为对照译文；Fragen nach dem Vortrag → `Rueckfragen.md`（答辩问答）。

Bedienung: ← → blättern, **F** Vollbild. 操作：左右键翻页，F 全屏。

---

## Folie 1 · Vom Beschreiben zum Modell　*≈ 35 s*

**DE**
Die Einführung hat drei Fragen offengelassen: Gilt der Stadt–Land-Unterschied auch im selben Bundesland und bei ähnlicher Struktur? Ist er in jeder Altersgruppe gleich? Und ändert er sich über die Wellen?

Dafür schätzen wir ein Modell je Welle mit 2.800 Beobachtungen, das sind 400 Kreise mal 7 Altersgruppen. Ich stelle unseren Modellvorschlag A1 vor und baue ihn in acht Schritten auf. Bei einem Schritt, den Strukturmerkmalen, sind wir unsicher; dazu hätten wir am Ende gern Ihre Einschätzung.

**中文**
前面的介绍部分留下了三个问题：城乡差异在同一个州、结构相似的地区还成立吗？它在每个年龄组都一样吗？它会随波次变化吗？

为此我们对每个波次各拟合一个模型，共 2.800 个观测值，即 400 个 Kreis 乘以 7 个年龄组。我来介绍我们的模型方案 A1，分八步搭建。其中有一步，也就是结构特征，我们还拿不准；最后很想听听您的意见。

---

## Folie 2 · Schritt ①: Offset　*≈ 30 s*

**DE**
München hat in Welle 5 bei den 0- bis 5-Jährigen zwölfmal so viele Fälle wie Eichsfeld, aber Eichsfeld hat die höhere Inzidenz, plus 36 Prozent. Wir wollen Inzidenzen vergleichen, keine Fallzahlen.

Deshalb steht die Bevölkerung als Offset im Modell, mit festem Koeffizienten 1. Alle anderen Terme erklären dann Unterschiede in der Inzidenz. Durch den Log-Link wirken sie multiplikativ: e hoch Beta ist das Inzidenzverhältnis, kurz IRR.

**中文**
在第 5 波，慕尼黑 0–5 岁组的病例数是艾希斯费尔德的十二倍，但艾希斯费尔德的发病率更高，高出 36%。我们要比较的是发病率，不是病例数。

所以模型里把人口作为 Offset，系数固定为 1。这样其他所有项解释的都是发病率的差异。由于使用对数连接函数，这些项的作用是乘法式的：e 的 β 次方就是发病率之比，简称 IRR。

---

## Folie 3 · Schritt ②: NB2 statt Poisson　*≈ 35 s*

**DE**
Fälle sind Zähldaten, also zuerst Poisson. Aber die Fälle streuen viel stärker: Die Pearson-Dispersion liegt im Median bei 28 statt bei 1. Der Grund sind Ausbrüche, Testintensität und lokale Regeln. NB2 gibt deshalb jeder Beobachtung, also jedem Kreis in jeder Altersgruppe, einen zusätzlichen Zufallsfaktor, und der verschwindet auch in großen Kreisen nicht.

Die negativ-binomiale Verteilung bildet das mit dem Parameter Theta ab. Die Dispersion sinkt auf 1,1. Mit Poisson wären die Standardfehler etwa fünfmal zu klein.

**中文**
病例是计数数据，所以先想到泊松分布。但病例的离散程度要大得多：Pearson 离散度的中位数是 28，而不是 1。原因是疫情暴发、检测强度和地方规定。所以 NB2 给每个观测值，也就是每个 Kreis 的每个年龄组，加上一个额外的随机因子，这个因子在大的 Kreis 里也不会消失。

负二项分布用参数 θ 来刻画这一点，离散度降到 1,1。如果用泊松，标准误大约会小五倍。

---

## Folie 4 · Schritt ③: Altersgruppe　*≈ 20 s*

**DE**
Jede Altersgruppe bekommt ihr eigenes Grundniveau, Beta null a. Die Gruppen liegen weit auseinander: Die 6- bis 17-Jährigen haben in Welle 5 gut doppelt so viele Fälle je 100.000 wie die 0- bis 5-Jährigen. Wir vergleichen deshalb immer innerhalb einer Altersgruppe.

**中文**
每个年龄组都有自己的基础水平 β₀ₐ。各组差距很大：在第 5 波，6–17 岁组每 10 万人的病例数是 0–5 岁组的两倍多。所以我们的比较始终是在同一个年龄组内部进行的。

---

## Folie 5 · Schritt ④: Kreistyp × Altersgruppe　*≈ 50 s*

**DE**
Das ist der Kern. Der Kreistyp k hat vier Stufen: k null ist die Großstadt und die Referenz, k eins ist städtisch, k zwei ländlich mit Verdichtung, k drei dünn besiedelt. Jede Altersgruppe bekommt ihre eigenen Effekte von k eins bis k drei gegenüber k null, Beta eins a k. Das sind drei Typen mal sieben Gruppen, also 21 Koeffizienten. Das IRR ist Inzidenz im Kreistyp k geteilt durch Inzidenz in der Großstadt, in derselben Altersgruppe.

Das Diagramm zeigt Welle 5 für k drei, also dünn besiedelte Kreise, noch ohne Bundesland und Strukturmerkmale: sieben verschiedene Werte, von 1,05 bis 1,18. Ob sie gleich sind, prüft der Haupttest, den ich gleich zeige.

**中文**
这是核心。Kreistyp k 有四个层级：k₀ 是大城市，也是参照组；k₁ 是城市型，k₂ 是有集聚趋势的乡村型，k₃ 是人口稀疏地区。每个年龄组都有自己的 k₁ 到 k₃ 相对 k₀ 的效应 β₁ₐ,ₖ。三种类型乘以七个年龄组，一共 21 个系数。IRR 就是 Kreistyp k 的发病率除以大城市的发病率，且在同一个年龄组内计算。

图中是第 5 波 k₃（人口稀疏地区）的结果，还没有加入 Bundesland 和结构特征：七个不同的数值，从 1,05 到 1,18。它们是否相等，由主检验来判断，我稍后会展示。

---

## Folie 6 · Schritt ⑤: Bundesland　*≈ 45 s*

**DE**
Das Bundesland wirkt auf zwei Wegen. Es hängt mit dem Kreistyp zusammen: Im Osten sind 48 Prozent der Kreise dünn besiedelt, im Westen nur 20. Und es hängt mit der Inzidenz zusammen, über Maßnahmen und Testregeln. Es ist also eine gemeinsame Ursache, ein Confounder. Gesucht ist der gestrichelte Pfad, der Kreistyp-Effekt. Deshalb vergleichen wir im selben Bundesland, mit eigenen Koeffizienten je Altersgruppe.

Hohle Punkte sind das Modell davor, gefüllte das Modell mit Bundesland. Bei den 0- bis 5-Jährigen sinkt das IRR von 1,12 auf 0,99, bei den 18- bis 39-Jährigen von 1,18 auf 1,14.

**中文**
Bundesland 通过两条路径起作用。它与 Kreistyp 相关：东部有 48% 的 Kreis 人口稀疏，西部只有 20%。它也与发病率相关，通过防疫措施和检测规则。所以它是共同原因，也就是混杂因素（Confounder）。我们要找的是虚线那条路径，即 Kreistyp 效应。因此我们在同一个州内部做比较，并且每个年龄组有自己的系数。

空心点是之前的模型，实心点是加入 Bundesland 之后的模型。0–5 岁组的 IRR 从 1,12 降到 0,99，18–39 岁组从 1,18 降到 1,14。

---

## Folie 7 · Schritt ⑥: Strukturmerkmale　*≈ 55 s*

**DE**
Jetzt drei Strukturmerkmale: die SGB-II-Quote, also Bürgergeld-Empfänger je 1.000 Einwohner als Maß für die soziale Lage, der Anteil 65+ und der Tourismus. Sie verändern das Ergebnis, aber nicht einheitlich. Bei den 0- bis 5-Jährigen sinkt das IRR von 0,99 auf 0,90, die Großstadt liegt jetzt vorn; bei den über 80-Jährigen steigt es von 1,09 auf 1,15. Das Beispiel Welle 6 unten zeigt: Am meisten verschiebt die SGB-II-Quote.

Das Schema zeigt das Problem: Diese Merkmale sind wahrscheinlich überwiegend Folgen des Kreistyps, also Mediatoren. Adjustieren wir sie, nehmen wir dem Kreistyp einen Teil seines Effekts und behalten nur den direkten Weg. Das ist eine Annahme, wir haben nur Querschnittsdaten. Ob die Merkmale ins Hauptmodell gehören, ist offen, dazu am Ende.

**中文**
现在是三个结构特征：SGB-II-Quote，即每 1.000 名居民中领取 Bürgergeld 的人数，代表社会状况；还有 65 岁以上人口占比和旅游业。它们会改变结果，但方向并不一致。0–5 岁组的 IRR 从 0,99 降到 0,90，现在大城市更高；80 岁以上组从 1,09 升到 1,15。下方第 6 波的例子说明：影响最大的是 SGB-II-Quote。

这张图说明了问题：这些特征很可能大部分是 Kreistyp 的结果，也就是 Mediator。如果对它们做调整，就会从 Kreistyp 的效应里拿走一部分，只剩下直接路径。这是一个假设，因为我们只有横断面数据。这些特征是否放进主模型，目前还没有定论，最后会讨论。

---

## Folie 8 · Schritt ⑦: Kreis-Intercept　*≈ 40 s*

**DE**
Die sieben Altersgruppen eines Kreises sind nicht unabhängig. Ein Kreis mit vielen Ausbrüchen liegt meist in mehreren Altersgruppen über der Vorhersage. Das bildet ein zufälliger Achsenabschnitt Gamma i ab, ein Wert je Kreis für alle Altersgruppen. Das ist etwas anderes als NB2 in Schritt zwei: Dort bekommt jede Altersgruppe in jedem Kreis ihren eigenen Zufallsfaktor, hier teilen sich alle sieben Altersgruppen eines Kreises einen gemeinsamen. Seine Größe, Sigma, liegt zwischen 0,08 in Welle 5 und 0,42 in Welle 1. Ohne Gamma i wären die Standardfehler und der Haupttest nicht korrekt.

**中文**
同一个 Kreis 的七个年龄组并不独立。一个暴发较多的 Kreis，通常在好几个年龄组里都高于预测值。随机截距 γᵢ 刻画的就是这一点：每个 Kreis 一个值，所有年龄组共用。这和第二步的 NB2 不同：NB2 是每个 Kreis 的每个年龄组各有自己的随机因子，这里是同一个 Kreis 的七个年龄组共用一个。它的大小 σ 在第 5 波是 0,08，在第 1 波是 0,42。没有 γᵢ，标准误和主检验都不正确。

---

## Folie 9 · Schritt ⑧: θ je Altersgruppe　*≈ 30 s*

**DE**
Zuletzt streuen Kinder und Ältere stärker als Erwachsene. Bei 1.000 erwarteten Fällen sind es bei den 0- bis 5-Jährigen etwa 17 Prozent, bei 40 bis 59 nur 3. Mit einem gemeinsamen Theta wäre die Dispersion bei den Jüngsten bis 3,4, die Intervalle wären zu schmal, genau dort, wo unsere Aussage liegt. Mit eigenem Theta je Altersgruppe liegt sie bei etwa 1.

**中文**
最后一点：儿童和老年人的离散程度比成年人更大。在预期 1.000 例时，0–5 岁组的相对波动约为 17%，40–59 岁组只有 3%。如果所有年龄组共用一个 θ，最年轻组的离散度会高达 3,4，置信区间就会过窄，而这恰恰是我们结论所在的地方。每个年龄组用自己的 θ，离散度就在 1 左右。

---

## Folie 10 · Modell A1 im Überblick　*≈ 25 s*

**DE**
Hier das vollständige Modell, jeder Term hat eine Aufgabe. Bundesland und Strukturmerkmale gehören zu Frage 1. Der rote Term, Beta eins a k, ist Frage 2 und der Kern: der Stadt–Land-Unterschied je Altersgruppe. Frage 3 beantworten wir mit einem Modell je Welle. Die übrigen Terme sorgen für einen fairen Vergleich und verlässliche Unsicherheit.

**中文**
这是完整的模型，每一项都有自己的作用。Bundesland 和结构特征对应问题 1。红色的 β₁ₐ,ₖ 对应问题 2，也是核心：每个年龄组的城乡差异。问题 3 通过每个波次各拟合一个模型来回答。其余各项的作用，是保证比较公平、不确定性可靠。

---

## Folie 11 · Ergebnis　*≈ 60 s*

**DE**
Oben steht der Haupttest je Welle: Sind die Kreistyp-Koeffizienten in allen sieben Altersgruppen gleich? Der Test umfasst alle drei Kreistypen, die Tabelle zeigt nur k drei. Likelihood-Quotienten-Test mit 18 Freiheitsgraden, Holm-korrigiert über acht Wellen. Signifikant ist er in W2 bis W6 und in W8, nicht in W1 und W7. W8 ist knapp, mit Bonferroni läge es bei 0,066.

Darunter das IRR für k drei, dünn besiedelte Kreise, gegenüber k null. Blau heißt Land höher. Die Effekte sind moderat, zwischen 0,6 und 1,3. Ich nenne nur, was auch ohne Strukturmerkmale gilt: Die 0- bis 5-Jährigen haben in W1, W6 und W8 in der Großstadt die höhere Inzidenz. In W5 liegen alle Gruppen ab 6 Jahren auf dem Land höher. Und die über 80-Jährigen liegen in W3 auf dem Land rund 30 Prozent höher.

**中文**
上面一行是每个波次的主检验：Kreistyp 的系数在七个年龄组中是否相同？检验包括全部三种 Kreistyp，表里只显示 k₃。这是似然比检验，自由度 18，并对八个波次做 Holm 校正。W2 到 W6 以及 W8 显著，W1 和 W7 不显著。W8 只是勉强显著，用 Bonferroni 校正是 0,066。

下面是 k₃（人口稀疏地区）相对 k₀ 的 IRR。蓝色表示农村更高。效应不大，在 0,6 到 1,3 之间。我只讲去掉结构特征后依然成立的结果：0–5 岁组在 W1、W6 和 W8 是大城市发病率更高；W5 中 6 岁以上的所有年龄组都是农村更高；80 岁以上组在 W3 农村高出约 30%。

---

## Folie 12 · Sensitivität: ohne Strukturmerkmale　*≈ 45 s, danach Diskussion*

**DE**
Zum Schluss die Frage, ob die drei Strukturmerkmale nötig sind. Hier dasselbe Modell nur mit Bundesland, ohne SGB-II-Quote, Anteil 65+ und Tourismus. In der zweiten Zeile steht zum Vergleich der Haupttest von A1.

Der Alterseffekt bleibt: Der Haupttest ist in W2 bis W8 signifikant, jetzt also auch in W7, nur W1 nicht. Aber die Höhe der Effekte ändert sich: Die 168 Kreistyp-Koeffizienten korrelieren nur mit 0,58 mit A1. Bei den 0- bis 5-Jährigen in W5 liegt das IRR bei 0,99 statt 0,90.

Welche Merkmale wir adjustieren, bestimmt also vor allem die Höhe der Effekte. Dazu hätten wir gern Ihre Einschätzung.

**中文**
最后一个问题：这三个结构特征是否必要？这里是同一个模型，只保留 Bundesland，去掉 SGB-II-Quote、65 岁以上占比和旅游业。第二行是 A1 的主检验，用来对比。

年龄效应依然存在：主检验在 W2 到 W8 都显著，也就是说 W7 现在也显著了，只有 W1 不显著。但效应的大小发生了变化：168 个 Kreistyp 系数与 A1 的相关系数只有 0,58。W5 的 0–5 岁组，IRR 是 0,99，而不是 0,90。

所以，调整哪些特征，主要决定的是效应的大小。关于这一点，我们很想听听您的意见。

---

*Zeitplan 时间安排：Summe der Folienzeiten ≈ 470 s ≈ 7,8 Minuten bei einem Zeitrahmen von 8 Minuten（模型部分共 8 分钟，约 1.015 个德语词）.*
