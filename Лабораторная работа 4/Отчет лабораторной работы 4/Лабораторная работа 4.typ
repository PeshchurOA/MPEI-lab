#import "@preview/modern-g7-32:0.2.0": abstract, appendix-heading, appendixes, enum-numbering, gost

#let student = "Пещур Олег Александрович"
#let title = "Восстанавливающееся напряжение на полюсах выключателя"
#let calc-dir = "/assets/"
#let inputs = "/assets/"
#let cap = csv(calc-dir + "Серия по ёмкости.csv", delimiter: ";").slice(1)
#let damp = csv(calc-dir + "Сравнение затухания.csv", delimiter: ";").slice(1)
#let shunt-model = csv(calc-dir + "Расчётные режимы по сопротивлению.csv", delimiter: ";").slice(1)
#let result = json(calc-dir + "Результаты.json")
#let critical = result.critical_experiment
#let stray = result.stray
#let phase = result.phase_estimate

#let val(x) = x.replace(".", ",")
#let capvalue(i, j) = val(cap.at(i).at(j))
#let dampvalue(i, j) = val(damp.at(i).at(j))
#let modelvalue(c, r, j) = val(shunt-model.find(row => row.at(0) == c and row.at(2) == r).at(j))
#let freq-source = result.source_frequency_hz
#let fmt(x, digits: 1) = {
  let r = calc.round(x, digits: digits)
  if digits == 0 {
    str(int(r))
  } else {
    let parts = str(r).split(".")
    let frac = parts.at(1, default: "")
    parts.first() + "," + frac + "0" * (digits - frac.len())
  }
}

#let page-margins = (left: 30mm, right: 15mm, top: 20mm, bottom: 20mm)
#show: gost.with(hide-title: true, year: 2026, add-pagebreaks: false, margin: page-margins)
#set document(title: "Лабораторная работа № 4. " + title, author: student)
#set text(font: "Times New Roman", size: 14pt, lang: "ru", hyphenate: true)
#set par(spacing: 0.45em)
#set figure.caption(separator: " – ")
#set math.equation(numbering: "(1)")
#show heading: set block(above: 1.0em, below: 0.65em)
#show heading: set text(hyphenate: false)
#show outline.entry: set text(hyphenate: false)
#show figure.caption: set text(size: 12pt, hyphenate: false)
#show figure: set par(first-line-indent: 0pt, leading: 0.3em, spacing: 0.35em)
#show table: set text(size: 12pt)
#show table: set par(first-line-indent: 0pt, leading: 0.25em)
#show table.header: set text(weight: "bold")
#set table(inset: 4pt, stroke: 0.5pt, align: center)
#set page(footer: context if counter(page).get().first() > 1 {
  align(center, move(dx: -7.5mm, counter(page).display()))
})

#let tab(body, caption) = figure(body, kind: table, supplement: [Таблица], caption: caption)
#let pic(path, caption, width: 100%) = figure(image(path, width: width), caption: caption)
#let osc(n, caption, width: 140mm) = {
  let suffix = if n == "1" { "" } else { " " + n }
  pic(inputs + "Изображение PNG" + suffix + ".png", caption, width: width)
}
#let graph(name, caption, width: 136mm) = pic(calc-dir + name + ".svg", caption, width: width)
#let equation-terms(body) = {
  set par(first-line-indent: 0pt)
  body
}

#align(center)[
  Министерство науки и высшего образования Российской Федерации

  #v(0.4cm)
  НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ\ УНИВЕРСИТЕТ «МЭИ»

  #v(0.5cm)
  Кафедра электромеханики, электрических\ и электронных аппаратов

  #v(3.3cm)
  *Лабораторная работа № 4*

  #text(size: 18pt, weight: "bold")[ВОССТАНАВЛИВАЮЩЕЕСЯ НАПРЯЖЕНИЕ\ НА ПОЛЮСАХ ВЫКЛЮЧАТЕЛЯ]
  #v(0.4cm)
  по дисциплине «Электрические и электронные аппараты»
]
#v(2.4cm)
#align(right, block(width: 105mm)[
  #set par(justify: false, first-line-indent: 0pt)
  Выполнил: #student\
  Группа: ЭЛ-01-24\
  Бригада: № 2\
  Проверил: Годяев В. К.
])
#v(1fr)
#align(center)[Москва 2026]
#pagebreak()

#outline(title: [Содержание], depth: 2)
#pagebreak()

= Цель работы и экспериментальная установка

Исследовать влияние шунтирующей ёмкости и сопротивления на частоту, максимум и среднюю скорость восстановления напряжения. По осциллограммам определить эквивалентные индуктивность и активное сопротивление цепи, сопоставить расчётную границу апериодического режима с опытом.

Однофазная установка питается напряжением около 10~В частоты #freq-source~Гц. Диод Q моделирует отключение тока в полюсе выключателя. В проводящий полупериод напряжение на нём близко к нулю. После перехода тока через нуль диод запирается, а между зажимами XS1 и XS2 возникает восстанавливающееся напряжение $u_("в")(t)$. Осциллограф регистрирует его по каналу CH1. Схема установки приведена на рисунке @bench.

#pic(calc-dir + "Схема стенда.svg", [Принципиальная электрическая схема лабораторной установки], width: 98mm) <bench>

При разомкнутом тумблере SA ветвь с ёмкостью C5 отключена. В одночастотной модели учитываются суммарная индуктивность $L = L_1 + L_2$ и активное сопротивление $R$ последовательной ветви с реакторами LR1 и LR2. Переключатель SA1 подключает конденсаторы C1–C4. Переключатель SA2 подключает резисторы R1–R4 или реостат R параллельно диоду Q. При отключённом шунте $R_("ш") = infinity$. Номиналы ступеней приведены в таблице @settings.

#tab(table(
  columns: (44mm, 1fr, 1fr, 1fr, 1fr, 1fr),
  inset: (x: 3pt, y: 3pt),
  align: (x, _) => if x == 0 { left } else { center },
  table.header([Положение], [1], [2], [3], [4], [5]),
  [SA1, ёмкость $C$, мкФ], [0,10], [0,25], [1,00], [2,00], [–],
  [SA2, шунт $R_("ш")$, кОм], [50], [15], [5], [1], [0–2,2],
), [Номинальные параметры ступеней переключателей SA1 и SA2]) <settings>

#pagebreak()
= Методика обработки осциллограмм

Для расчёта параметров переходного процесса используется одночастотная схема замещения первой гасящей фазы выключателя, приведённая на рисунке @equiv. Шунтирующая ёмкость $C$ и активное сопротивление $R_("ш")$ включены параллельно межконтактному промежутку Q между узлами измерения $u_("в")(t)$.

#pic(calc-dir + "Схема замещения.svg", [Одночастотная схема замещения цепи при отключении короткого замыкания], width: 90mm) <equiv>

Период собственных колебаний $T_0$ находили по горизонтальному интервалу $Delta x$ между одноимёнными максимумами, охватывающему $n$ полных периодов. Первый пик $U_1$ отсчитывали по вертикальному отклонению $Delta y$ от уровня при открытом диоде. Коэффициент щупа равен 1×.

$ T_0 = k_t frac(Delta x, n), quad f_0 = frac(1, T_0), quad U_1 = k_u Delta y, $ <readout>

#equation-terms[
  где $k_t$ – масштаб времени, мкс/дел.; #linebreak()
  $Delta x$ – горизонтальный интервал, дел.; #linebreak()
  $n$ – число полных периодов в интервале; #linebreak()
  $k_u$ – масштаб напряжения, В/дел.; #linebreak()
  $Delta y$ – вертикальный интервал, дел.
]

Средняя скорость восстановления напряжения за время нарастания до первого максимума $t_1 = T_0 slash 2$ рассчитывалась по выражению

$ s_("ср") = frac(U_1, T_0 slash 2) = 2 f_0 U_1. $ <s-slope>

Режим связи входа осциллографа (AC или DC) указан в таблице @cap-table. При связи AC разделительный конденсатор подавляет постоянную составляющую и может менять форму медленной огибающей. Для обоих типов связи напряжение первого пика отсчитывали от уровня непосредственно перед фронтом.

Эквивалентную индуктивность определяли при разомкнутом шунте по четырём значениям ёмкости. Влияние шунта исследовали при $C = upright("0,10")$~мкФ и при отключённых C1–C4. Для $C = upright("0,25")$~мкФ осциллограмма без шунта использована как исходная точка для расчёта зависимостей от $R_("ш")$. Осциллограммы приведены на рисунке @osc-main и в приложении А.

#pagebreak()
= Влияние шунтирующей ёмкости

При отключённом шунте ($R_("ш") = infinity$) и малом активном сопротивлении реакторов затухание слабо влияет на период свободных колебаний, поэтому собственная частота контура близка к частоте идеального $L C$-контура $f_0 approx (2 pi sqrt(L C))^(-1)$. Отсюда эквивалентная индуктивность установки для каждого из четырёх значений ёмкости и её среднее значение равны:

$ L_i = frac(1, 4 pi^2 f_(0 i)^2 C_i) = frac(T_(0 i)^2, 4 pi^2 C_i), quad overline(L) = frac(1, 4) sum_(i=1)^4 L_i. $ <inductance>

Результаты обработки осциллограмм (рисунки @osc-main, @osc-a1, @osc-a2 и @osc-a3) сведены в таблицу @cap-table, где наряду с первым пиком $U_1$ указано наибольшее значение напряжения $U_("наиб")$ на наблюдаемом интервале полуволны.

#tab(table(
  columns: (14mm, 12mm, 17mm, 15mm, 15mm, 15mm, 18mm, 15mm, 20mm, 19mm),
  inset: (x: 2.5pt, y: 4pt),
  table.header([$C$,\ мкФ], [Вход\ CH1], [$k_t$,\ мкс/дел], [$k_u$,\ В/дел], [$T_0$,\ мкс],
    [$U_1$,\ В], [$U_("наиб")$,\ В], [$f_0$,\ кГц], [$s_("ср")$,\ В/мс], [$L_i$,\ мГн]),
  ..cap.enumerate().map(((i, row)) => (
    val(row.at(0)), if i < 2 { [AC] } else { [DC] }, val(row.at(3)), val(row.at(4)), val(row.at(5)),
    val(row.at(6)), val(row.at(10)), val(row.at(7)), val(row.at(8)), val(row.at(9)),
  )).flatten(),
), [Результаты при изменении шунтирующей ёмкости]) <cap-table>

Для $C_1 = upright(#capvalue(0, 0))$~мкФ получены $T_(0 1) = upright(#fmt(result.first_point_period_us))$~мкс и $U_1 = upright(#capvalue(0, 6))$~В. По формулам (@readout) и (@s-slope) отсюда $f_(0 1) approx upright(#capvalue(0, 7))$~кГц и $s_("ср") = 2 dot upright(#fmt(result.first_point_frequency_khz, digits: 3)) dot upright(#capvalue(0, 6)) approx upright(#capvalue(0, 8))$~В/мс. Из формулы (@inductance) получаем

#math.equation(block: true, numbering: none, $L_1 = frac((upright(#fmt(result.first_point_period_us)) dot 10^(-6))^2, 4 pi^2 dot upright(#capvalue(0, 0)) dot 10^(-6)) approx upright(#capvalue(0, 9) " мГн").$)

Оценки $L_i$ лежат в интервале #fmt(result.L_min_mH, digits: 2)–#fmt(result.L_max_mH, digits: 2)~мГн. Среднее $overline(L) = upright(#fmt(result.L_mean_mH, digits: 2))$~мГн. Разброс #fmt(result.L_relative_span_percent)~% позволяет использовать одно значение $overline(L)$ для расчёта частоты на рисунке @c-freq.

#graph("Частота от C", [Зависимость собственной частоты восстанавливающегося напряжения от ёмкости], width: 130mm) <c-freq>

#pagebreak()
На рисунке @c-max отдельно показаны первый пик $U_1(C)$ и наибольший пик $U_("наиб")(C)$. Зависимость средней скорости восстановления $s_("ср")(C)$ приведена на рисунке @c-slope.

#graph("Амплитуда от C", [Зависимость первого и наибольшего пиков от ёмкости], width: 128mm) <c-max>

#graph("Скорость от C", [Зависимость средней скорости восстановления напряжения от ёмкости], width: 128mm) <c-slope>

Первый пик находится в интервале #fmt(result.first_peak_min_v)–#fmt(result.first_peak_max_v)~В. При слабом затухании и почти постоянном напряжении источника на фронте он близок к $2 U_0$. Скорость восстановления уменьшилась в #fmt(result.speed_ratio) раза, с #capvalue(0, 8) до #capvalue(3, 8)~В/мс. При малом разбросе $U_1$ основную роль сыграло снижение частоты $f_0 prop 1 slash sqrt(C)$.

#pagebreak()
При #capvalue(2, 0)~мкФ наибольшим оказался третий пик, #capvalue(2, 10)~В (рисунок @osc-a3). При #capvalue(3, 0)~мкФ наибольшим был второй пик, #capvalue(3, 10)~В (рисунок @osc-main). Если сопротивление $R$, найденное по затуханию, использовать и на частоте #freq-source~Гц, оценка для последовательной цепи даёт $omega overline(L) approx upright(#fmt(phase.reactance_ohm))$~Ом, $R approx upright(#fmt(result.series_R_estimate_ohm))$~Ом и $phi = arctan(omega overline(L) slash R) approx #fmt(phase.degrees, digits: 0) degree$. При таком сдвиге от нуля тока до вершины питающей полуволны проходит около #fmt(phase.time_to_crest_ms)~мс. При полупериодах колебаний #fmt(phase.large_C_first_peak_min_ms, digits: 2)–#fmt(phase.large_C_first_peak_max_ms, digits: 2)~мс несколько первых пиков приходятся на нарастающую часть полуволны. С этим согласуется рост последующих пиков на осциллограммах.

#osc(cap.at(3).at(1), [Напряжение при $C = upright(#capvalue(3, 0))$~мкФ ($R_("ш") = infinity$, вход DC): первый пик #capvalue(3, 6)~В, наибольший #capvalue(3, 10)~В], width: 136mm) <osc-main>

#pagebreak()
= Влияние шунтирующего сопротивления

== Экспериментальное исследование при ёмкости 0,10 мкФ

На рисунке @damp-plot совмещены по началу фронта осциллограммы при $C = upright(#capvalue(0, 0))$~мкФ. Исходные осциллограммы приведены на рисунках @osc-a1, @osc-50, @osc-15, @osc-5 и @osc-1. Размахи $A_1$ и $A_2$ измеряли от максимума до следующего минимума в соседних периодах.

#graph("Затухание колебаний", [Осциллограммы при $C = upright(#capvalue(0, 0))$~мкФ и разных сопротивлениях шунта], width: 126mm) <damp-plot>

Показатель затухания $a$, эквивалентное активное сопротивление последовательной ветви $R$ (из опыта без шунта с показателем $a_0$) и экспериментальная оценка шунтирующего сопротивления $R_("ш, оц")$ связаны соотношениями:

$ a = frac(ln(A_1 slash A_2), T_0), quad R approx 2 overline(L) a_0, quad
  R_("ш, оц") approx frac(1, 2 C (a - a_0)). $ <damping>

Без шунта $A_1 = upright(#dampvalue(0, 6))$~В и $A_2 = upright(#dampvalue(0, 7))$~В. По неокруглённым отсчётам получаем $a_0 = upright(#fmt(result.baseline_decay_s_inv))$~с#super[−1] и $R approx 2 dot upright(#fmt(result.L_mean_mH / 1000, digits: 5)) dot upright(#fmt(result.baseline_decay_s_inv)) approx upright(#fmt(result.series_R_estimate_ohm))$~Ом. Результаты по ступеням SA2 сведены в таблицу~@damp-table.

#tab(table(
  columns: (14mm, 14mm, 15mm, 15mm, 14mm, 18mm, 15mm, 15mm, 21mm, 19mm),
  inset: (x: 2pt, y: 2.5pt),
  table.header([SA2], [$R_("ш")$,\ кОм], [$T_0$,\ мкс], [$f_0$,\ кГц], [$U_1$,\ В], [$s_("ср")$,\ В/мс], [$A_1$,\ В], [$A_2$,\ В], [#box[$a$, с#super[−1]]], [$R_("ш, оц")$,\ кОм]),
  ..damp.map(row => (
    row.at(12), if row.at(13) == "inf" { [$infinity$] } else { val(row.at(13)) },
    val(row.at(2)), val(row.at(4)), val(row.at(3)), val(row.at(5)),
    val(row.at(6)), val(row.at(7)), val(row.at(10)),
    if row.at(13) == "inf" { [–] } else { fmt(float(row.at(11))) },
  )).flatten(),
), [Экспериментальные параметры переходного процесса при $C = upright("0,10")$~мкФ]) <damp-table>

Шунт 1~кОм увеличил показатель затухания примерно в #fmt(result.damping_ratio, digits: 0) раз: часть энергии колебаний рассеялась в резисторе. Первый пик снизился с #dampvalue(0, 3) до #dampvalue(4, 3)~В, а средняя скорость с #dampvalue(0, 5) до #dampvalue(4, 5)~В/мс. На ступени 50~кОм разность $a - a_0$ мала: полученная оценка #fmt(float(damp.at(1).at(11)))~кОм близка к номиналу, но при слабом затухании заметно чувствительна к погрешности отсчёта размахов в пределах толщины следа луча.

#pagebreak()
== Расчётные характеристики и переход к апериодическому режиму

На фронте первого пика напряжение источника приближённо заменяем постоянной ступенью $U_0$. Для схемы замещения на рисунке @equiv получаем

$ L C frac(dif^2 u_("в"), dif t^2) + (R C + frac(L, R_("ш"))) frac(dif u_("в"), dif t) + (1 + frac(R, R_("ш"))) u_("в") = U_0. $ <ode>

Коэффициент затухания $a$ и угловая частота свободных колебаний $omega_("д")$ равны:

$ a = frac(1, 2) (frac(R, L) + frac(1, R_("ш") C)), quad
  omega_("д")^2 = frac(1, L C) - frac(1, 4) (frac(R, L) - frac(1, R_("ш") C))^2. $ <damped-frequency>

При нулевых начальных условиях ($u_("в")(0) = 0$, $i_C(0) = 0$) и установившемся уровне $U_("уст") = U_0 slash (1 + R slash R_("ш"))$ первый максимум наступает при $t_1 = pi slash omega_("д")$:

$ f_0 = frac(omega_("д"), 2 pi), quad
  U_1 = U_("уст") (1 + exp(-a t_1)). $ <first-peak>

Величина $U_0$ определена по первому пику без шунта с учётом затухания. Для #capvalue(0, 0) и #capvalue(1, 0)~мкФ получены #fmt(result.critical.at(0).U_source_V, digits: 2) и #fmt(result.critical.at(1).U_source_V, digits: 2)~В.

В классической модели преимущественно индуктивного КЗ напряжение источника в начале отсчёта близко к вершине синусоиды. При #freq-source~Гц условию $1-cos(omega t_1) <= upright(#fmt(result.crest_change_pct / 100, digits: 2))$ соответствует предел #fmt(result.model_peak_limit_us / 1000, digits: 2)~мс. По этому критерию ограничен диапазон кривых пика и скорости. При расчётном фазовом угле стенда около #fmt(phase.degrees, digits: 0)° за #fmt(phase.first_peak_ms, digits: 2)~мс, характерные для #capvalue(0, 0)~мкФ, синусоида меняется примерно на #fmt(phase.short_front_change_pct_amplitude, digits: 0)~% амплитуды. При шунте 1~кОм расчёт первого пика даёт #modelvalue("0.10", "1", 5)~В, а опыт #dampvalue(4, 3)~В. Для #capvalue(1, 0)~мкФ и 1~кОм расчётная скорость равна #modelvalue("0.25", "1", 6)~В/мс.

Граница апериодического режима отвечает условию $omega_("д") = 0$. При малом $R$ критическое шунтирующее сопротивление определяется формулой

$ R_("кр") = frac(1, 2) sqrt(frac(overline(L), C)). $ <critical>

Для #capvalue(0, 0) и #capvalue(1, 0)~мкФ формула (@critical) даёт #fmt(result.critical.at(0).Rcrit_ohm, digits: 0) и #fmt(result.critical.at(1).Rcrit_ohm, digits: 0)~Ом. С учётом $R$ по формуле (@damped-frequency) получены #fmt(result.critical.at(0).Rcrit_series_ohm, digits: 0) и #fmt(result.critical.at(1).Rcrit_series_ohm, digits: 0)~Ом.

При #capvalue(0, 0)~мкФ видимые колебания исчезли при отсчёте реостата около #fmt(critical.R_exp_ohm / 1000)~кОм. Фронт без различимых колебаний показан на рисунке @osc-aper. При этом сопротивлении расчётный выброс над установившимся уровнем составляет #fmt(100 * critical.overshoot_fraction)~% (#fmt(critical.overshoot_V, digits: 2)~В). Это #fmt(critical.overshoot_div, digits: 2) деления при #box[5~В/дел], поэтому выброс трудно различить по толщине следа.

#pagebreak()
На рисунках @r-freq, @r-max и @r-slope сплошные и штриховые линии соответствуют расчёту при #capvalue(0, 0) и #capvalue(1, 0)~мкФ. Опытные точки относятся к #capvalue(0, 0)~мкФ. Кривые частоты доведены до нуля при расчётных критических сопротивлениях с учётом $R$.

#graph("Частота от R", [Зависимость частоты собственных колебаний от сопротивления шунта], width: 132mm) <r-freq>

#graph("Амплитуда от R", [Зависимость первого максимума напряжения от сопротивления шунта], width: 132mm) <r-max>

#graph("Скорость от R", [Зависимость средней скорости восстановления напряжения от сопротивления шунта], width: 132mm) <r-slope>

#pagebreak()
== Исследование при отключённых внешних конденсаторах

При отключённых конденсаторах C1–C4 контур замыкается через собственную ёмкость установки и входа осциллографа $C_0$. Без шунта период высокочастотных колебаний по рисунку @osc-stray-period составляет #fmt(stray.period_us)~мкс, а соответствующая частота #fmt(stray.frequency_kHz)~кГц. Из формулы (@inductance) выражаем ёмкость, затем по формуле (@critical) находим критическое сопротивление.

$ C_0 = frac(1, 4 pi^2 overline(L) f_(0 0)^2) approx upright(#fmt(stray.C_nF, digits: 2) " нФ"), quad
  R_("кр" 0) = frac(1, 2) sqrt(frac(overline(L), C_0)) approx upright(#fmt(stray.Rcrit_ohm / 1000, digits: 1) " кОм"). $ <stray-calc>

Без внешней ёмкости и шунта выброс достигает #fmt(stray.peak_V)~В (рисунок @osc-stray-peak). Это более чем вдвое выше наибольшего пика при подключённых конденсаторах C1–C4. Формы фронта при разных положениях SA2 сопоставлены в таблице @stray-table.

#tab(table(
  columns: (28mm, 1fr),
  align: (x, _) => if x == 0 { center } else { left },
  table.header([$R_("ш")$, кОм], [Характер переходного напряжения после запирания диода]),
  [$infinity$], [Интенсивный высокочастотный пакет колебаний с пиком до #fmt(stray.peak_V)~В (рисунок @osc-stray-peak)],
  [50], [Пакет затухающих колебаний на начальном участке фронта (рисунок @osc-stray-50)],
  [15], [Длительность пакета колебаний и начальный выброс заметно снижены (рисунок @osc-stray-15)],
  [5], [Одиночный сильно сглаженный выброс вблизи границы режима (рисунок @osc-stray-5)],
  [1], [Монотонный апериодический подъём напряжения без колебаний (рисунок @osc-stray-1)],
), [Форма восстанавливающегося напряжения при отключённых C1–C4]) <stray-table>

При 5~кОм на фронте виден короткий выброс, а при 1~кОм подъём напряжения монотонен. Расчётная граница #fmt(stray.Rcrit_ohm / 1000)~кОм лежит между этими ступенями, что согласуется с наблюдаемым изменением фронта.

#pagebreak()
= Выводы

+ При увеличении ёмкости без шунта с #capvalue(0, 0) до #capvalue(3, 0)~мкФ частота снизилась с #capvalue(0, 7) до #capvalue(3, 7)~кГц. Средняя скорость восстановления уменьшилась с #capvalue(0, 8) до #capvalue(3, 8)~В/мс при изменении первого пика в пределах #fmt(result.first_peak_min_v)–#fmt(result.first_peak_max_v)~В. По частотам получена эквивалентная индуктивность около #fmt(result.L_mean_mH)~мГн. При #capvalue(2, 0) и #capvalue(3, 0)~мкФ последующие пики достигают #capvalue(2, 10) и #capvalue(3, 10)~В. Рост этих пиков согласуется с тем, что после запирания диода питающая полуволна ещё нарастает.

+ По затуханию без шунта получена оценка активного сопротивления цепи #fmt(result.series_R_estimate_ohm)~Ом. При #capvalue(0, 0)~мкФ шунт 1~кОм увеличил показатель затухания с #dampvalue(0, 10) до #fmt(float(damp.at(4).at(10)), digits: 0)~с#super[−1]. Резистор рассеивает часть энергии колебаний. Первый пик при этом уменьшился с #dampvalue(0, 3) до #dampvalue(4, 3)~В, средняя скорость с #dampvalue(0, 5) до #dampvalue(4, 5)~В/мс.

+ Расчётные критические сопротивления с учётом $R$ равны #fmt(result.critical.at(0).Rcrit_series_ohm, digits: 0) и #fmt(result.critical.at(1).Rcrit_series_ohm, digits: 0)~Ом для #capvalue(0, 0) и #capvalue(1, 0)~мкФ. При #capvalue(0, 0)~мкФ видимые колебания исчезли при отсчёте около #fmt(critical.R_exp_ohm / 1000)~кОм. Рассчитанный для этого сопротивления выброс занимает около #fmt(critical.overshoot_div, digits: 2) деления шкалы. Поэтому визуальная граница зависит от разрешения отсчёта.

+ При отключённых C1–C4 частота высокочастотных колебаний равна #fmt(stray.frequency_kHz)~кГц. Ей соответствует собственная ёмкость около #fmt(stray.C_nF, digits: 2)~нФ. Выброс без шунта достиг #fmt(stray.peak_V)~В. Переход от выброса при 5~кОм к монотонному фронту при 1~кОм согласуется с расчётной границей около #fmt(stray.Rcrit_ohm / 1000)~кОм. В выключателе условие отсутствия повторного пробоя состоит в том, что электрическая прочность промежутка $u_("пр")(t)$ выше $|u_("в")(t)|$. Ёмкость замедляет рост напряжения, а резистивный шунт уменьшает выброс.

#pagebreak()
#show: appendixes
#appendix-heading("справочное")[Осциллограммы восстанавливающегося напряжения] <osc-appendix>

На рисунках @osc-a1–@osc-a3 показано напряжение без шунта при #capvalue(0, 0), #capvalue(1, 0) и #capvalue(2, 0)~мкФ. Осциллограмма для #capvalue(3, 0)~мкФ приведена на рисунке @osc-main. Рисунки @osc-50–@osc-1 относятся к ступеням шунта при #capvalue(0, 0)~мкФ. Фронт при подборе режима показан на рисунке @osc-aper. Рисунки @osc-stray-period–@osc-stray-1 относятся к опытам при отключённых C1–C4.

#let cap-osc(i, mode) = osc(
  cap.at(i).at(1),
  [Режим $R_("ш") = infinity$, $C = upright(#capvalue(i, 0))$~мкФ, вход #mode#if i == 2 [: $U_1 = #capvalue(i, 6)$~В, $U_("наиб") = #capvalue(i, 10)$~В]],
  width: 140mm,
)
#cap-osc(0, "AC") <osc-a1>

#cap-osc(1, "AC") <osc-a2>

#pagebreak()
#cap-osc(2, "DC") <osc-a3>

#osc("21", [$C = upright("0,10")$~мкФ, SA2 = 1 ($R_("ш") = 50$~кОм), #box[50~мкс/дел], #box[5~В/дел]], width: 140mm) <osc-50>

#pagebreak()
#osc("4", [$C = upright("0,10")$~мкФ, SA2 = 2 ($R_("ш") = 15$~кОм), #box[100~мкс/дел], #box[5~В/дел]], width: 140mm) <osc-15>

#osc("10", [$C = upright("0,10")$~мкФ, SA2 = 3 ($R_("ш") = 5$~кОм), #box[50~мкс/дел], #box[5~В/дел]], width: 140mm) <osc-5>

#pagebreak()
#osc("16", [$C = upright("0,10")$~мкФ, SA2 = 4 ($R_("ш") = 1$~кОм), #box[50~мкс/дел], #box[5~В/дел]], width: 140mm) <osc-1>

#osc("3", [Фронт без различимых колебаний, #box[1~мс/дел], #box[5~В/дел]], width: 140mm) <osc-aper>

#pagebreak()
#osc("14", [Высокочастотные колебания при отключённых C1–C4 и $R_("ш") = infinity$, #box[100~мкс/дел], #box[2~В/дел]], width: 118mm) <osc-stray-period>

#osc("2", [Максимальный выброс при отключённых C1–C4 и $R_("ш") = infinity$, #box[1~мс/дел], #box[10~В/дел]], width: 118mm) <osc-stray-peak>

#osc("29", [Отключённые C1–C4, SA2 = 1 ($R_("ш") = 50$~кОм), #box[500~мкс/дел], #box[5~В/дел]], width: 118mm) <osc-stray-50>

#pagebreak()
#osc("8", [Отключённые C1–C4, SA2 = 2 ($R_("ш") = 15$~кОм), #box[500~мкс/дел], #box[10~В/дел]], width: 118mm) <osc-stray-15>

#osc("15", [Отключённые C1–C4, SA2 = 3 ($R_("ш") = 5$~кОм), #box[500~мкс/дел], #box[10~В/дел]], width: 118mm) <osc-stray-5>

#osc("30", [Отключённые C1–C4, SA2 = 4 ($R_("ш") = 1$~кОм), #box[500~мкс/дел], #box[5~В/дел]], width: 118mm) <osc-stray-1>
