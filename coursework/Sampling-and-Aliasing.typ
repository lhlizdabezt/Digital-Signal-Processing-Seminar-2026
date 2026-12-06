#let student = (
  name: "Lương Hải Long",
  id: "Withheld",
  university_top: "ĐẠI HỌC QUỐC GIA THÀNH PHỐ HỒ CHÍ MINH",
  university_name: "TRƯỜNG ĐẠI HỌC KHOA HỌC TỰ NHIÊN",
  faculty: "KHOA ĐIỆN TỬ - VIỄN THÔNG",
  course: "DIGITAL SIGNAL PROCESSING",
  homework: "HOMEWORK #1",
  class_name: "22DTV_CLC1",
  city_time: "Thành phố Hồ Chí Minh, tháng 5 năm 2026",
)

#set document(title: student.homework, author: student.name)
#set page(
  paper: "a4",
  margin: (top: 2cm, bottom: 2cm, left: 2.5cm, right: 2cm),
)
#set text(
  font: "Times New Roman",
  size: 13pt,
  lang: "vi",
  top-edge: 0.8em,
  bottom-edge: -0.2em,
)
#set par(
  justify: true,
  leading: 0.88em,
  first-line-indent: (amount: 1.25cm, all: true),
)
#set heading(numbering: none)
#set math.equation(numbering: none)
#show math.equation: set block(breakable: true)

#let page_footer = context align(right)[#counter(page).display()]

#let noindent(body) = [
  #set par(first-line-indent: 0pt)
  #body
]

#let callout(title, body) = block(
  width: 100%,
  inset: 8pt,
  fill: luma(246),
  stroke: 0.55pt + luma(170),
  radius: 4pt,
  breakable: true,
  [
    #set par(first-line-indent: 0pt, justify: true)
    #text(weight: "bold")[#title]
    #v(0.04cm)
    #body
  ],
)

#let statement(body) = callout([Đề bài.], body)

#let answer(body) = block(
  width: 100%,
  inset: 8pt,
  fill: rgb("#f7fbf8"),
  stroke: 0.75pt + rgb("#4f7f5f"),
  radius: 4pt,
  breakable: true,
  [
    #set par(first-line-indent: 0pt, justify: true)
    #text(weight: "bold")[Kết quả cuối.]
    #v(0.04cm)
    #body
  ],
)

#let cellhead(body) = [
  #set par(first-line-indent: 0pt, justify: false)
  #text(weight: "bold")[#body]
]

#let cell(body) = [
  #set par(first-line-indent: 0pt, justify: true)
  #body
]

#show heading.where(level: 1): it => [
  #pagebreak(weak: true)
  #v(0.08cm)
  #align(center)[#text(15.5pt, weight: "bold")[#it.body]]
  #v(0.10cm)
  #align(center)[#rect(width: 6.2cm, height: 0.65pt, fill: black)]
  #v(0.20cm)
]

#show heading.where(level: 2): it => block(width: 100%, breakable: true, [
  #set par(first-line-indent: 0pt, justify: false)
  #v(0.10cm)
  #text(13.5pt, weight: "bold")[#it.body]
  #v(0.05cm)
])

#let cover_page() = [
  #set page(numbering: none, footer: none)
  #rect(
    stroke: 4.2pt,
    inset: 7pt,
    width: 100%,
    height: 100%,
    [
      #rect(
        stroke: 1.1pt,
        inset: 13pt,
        width: 100%,
        height: 100%,
        [
          #align(center)[
            #stack(
              dir: ttb,
              spacing: 0.13cm,
              text(12pt, weight: "bold")[#student.university_top],
              text(12pt, weight: "bold")[#student.university_name],
              text(12pt, weight: "bold")[#student.faculty],
            )
          ]

          #v(1.10cm)
          #align(center)[#text(13pt, weight: "bold")[#student.course]]
          #v(0.14cm)
          #align(center)[#text(13pt, weight: "bold")[#student.homework]]
          #v(0.25cm)
          #align(center)[#rect(width: 4.1cm, height: 0.7pt, fill: black)]

          #v(1.10cm)
          #align(center)[#text(
            17pt,
            weight: "bold",
          )[LỜI GIẢI BÀI TẬP LẤY MẪU VÀ ALIASING]]
          #v(0.20cm)
          #align(center)[#rect(width: 10.8cm, height: 0.7pt, fill: black)]

          #v(1.05cm)
          #grid(
            columns: (4.2cm, 0.28cm, 1fr),
            row-gutter: 0.18cm,
            [Sinh viên thực hiện], [:], [#student.name],
            [Mã số sinh viên], [:], [#student.id],
            [Lớp], [:], [#student.class_name],
            [Học phần], [:], [#student.course],
          )

          #v(1fr)
          #align(center)[#text(12pt, weight: "bold")[#student.city_time]]
        ],
      )
    ],
  )
  #pagebreak()
]

#cover_page()

#set page(numbering: "1", footer: page_footer)
#counter(page).update(1)

= CƠ SỞ ĐỐI CHIẾU THEO BÀI GIẢNG

#callout([Giả thiết khôi phục], [
  Trong bài làm này, "tín hiệu khôi phục" được hiểu theo đúng dạng bài trong Lecture 1 và Lecture 2: sau khi lấy mẫu, tín hiệu được khôi phục bằng dải Nyquist trung tâm qua bộ lọc lý tưởng. Vì vậy cần tìm tần số tương đương nằm trong khoảng $[-F_s / 2, F_s / 2]$; nếu tần số tương đương âm thì hàm sin bị đảo pha.
])

#noindent[
  Theo Lecture 1, lấy mẫu đều một tín hiệu tương tự $x_a(t)$ với chu kỳ lấy mẫu $T_s$ tạo ra dãy rời rạc:
]

$ x[n] = x_a(n T_s), " với " F_s = 1 / T_s $

#noindent[
  Để tránh aliasing, tốc độ lấy mẫu phải lớn hơn hai lần tần số lớn nhất trong tín hiệu:
]

$ F_s > 2 F_M $

#noindent[
  Giới hạn $2F_M$ được gọi là Nyquist rate, còn dải tần trung tâm dùng để khôi phục là:
]

$ -F_s / 2 <= F_"rec" <= F_s / 2 $

#noindent[
  Theo Lecture 2, các tần số sau lấy mẫu sai khác nhau một bội nguyên của $F_s$:
]

$ F_"rec" = F_0 - m F_s, " với " m in ZZ $

#noindent[
  Chọn $m$ sao cho $F_"rec"$ nằm trong dải Nyquist. Với hàm sin, dấu của tần số rất quan trọng:
]

$ sin(2 pi (-F) t) = - sin(2 pi F t) $

#noindent[
  Với hàm cos thì không có đảo dấu vì cos là hàm chẵn:
]

$ cos(2 pi (-F) t) = cos(2 pi F t) $

= BÀI 1

#statement[
  Cho tín hiệu tương tự $x(t) = sin(200 pi t)$, với $t$ tính bằng giây. Xác định tín hiệu tương tự khôi phục khi lấy mẫu tại $F_s = 120 "Hz"$ và $F_s = 240 "Hz"$.
]

== Bước 1: Đưa tín hiệu về dạng chuẩn

#noindent[
  So sánh với dạng tổng quát $sin(2 pi F_0 t)$:
]

$
  x(t) & = sin(200 pi t) \
       & = sin(2 pi dot 100 dot t)
$

#noindent[
  Suy ra tần số analog của tín hiệu gốc là:
]

$ F_0 = 100 "Hz" $

== Câu a: $F_s = 120 "Hz"$

#noindent[
  Dải Nyquist khi lấy mẫu ở $120 "Hz"$ là:
]

$
  -F_s / 2 <= F_"rec" <= F_s / 2
  => -60 "Hz" <= F_"rec" <= 60 "Hz"
$

#noindent[
  Vì $100 "Hz"$ nằm ngoài dải này, tín hiệu bị alias. Chọn $m = 1$:
]

$
  F_"rec" & = F_0 - m F_s \
          & = 100 - 1 dot 120 \
          & = -20 "Hz"
$

#noindent[
  Ta kiểm tra lại trực tiếp trên dãy mẫu:
]

$
  x[n] & = sin(200 pi dot n / 120) \
       & = sin((5 pi n) / 3) \
       & = sin(2 pi n - (pi n) / 3) \
       & = - sin((pi n) / 3)
$

#noindent[
  Dãy $-sin(pi n / 3)$ tương ứng với tín hiệu tương tự khôi phục có tần số $20 "Hz"$ và bị đảo pha:
]

$
  x_0(t) & = sin(2 pi dot (-20) dot t) \
         & = sin(-40 pi t) \
         & = - sin(40 pi t)
$

#answer[
  $ x_0(t) = - sin(40 pi t) $
]

== Câu b: $F_s = 240 "Hz"$

#noindent[
  Dải Nyquist khi lấy mẫu ở $240 "Hz"$ là:
]

$ -120 "Hz" <= F_"rec" <= 120 "Hz" $

#noindent[
  Vì $F_0 = 100 "Hz"$ nằm trong dải Nyquist, tín hiệu không bị alias:
]

$ F_"rec" = 100 "Hz" $

#answer[
  $ x_0(t) = sin(200 pi t) $
]

= BÀI 2

#statement[
  Cho tín hiệu tương tự $x(t) = 4 + 2 cos(2 pi t) + 6 cos(8 pi t)$, với $t$ tính bằng giây.

  a. Xác định Nyquist rate của tín hiệu.

  b. Nếu tín hiệu được lấy mẫu tại một nửa Nyquist rate, tìm tín hiệu tương tự khôi phục.
]

== Bước 1: Tách các thành phần tần số

$
  x(t) & = 4 + 2 cos(2 pi t) + 6 cos(8 pi t) \
       & = 4 + 2 cos(2 pi dot 1 dot t) + 6 cos(2 pi dot 4 dot t)
$

#noindent[
  Các thành phần tần số là:
]

$ F = 0 "Hz", " " F = 1 "Hz", " " F = 4 "Hz" $

#noindent[
  Tần số lớn nhất của tín hiệu:
]

$ F_M = 4 "Hz" $

== Câu a: Nyquist rate

#noindent[
  Nyquist rate là giới hạn $2F_M$:
]

$ F_"Nyq" = 2 F_M = 2 dot 4 = 8 "Hz" $

#answer[
  Nyquist rate của tín hiệu là $8 "Hz"$. Theo cách gọi trong đề, nếu "Nyquist frequency" được hiểu là tần số lớn nhất của tín hiệu thì giá trị tương ứng là $4 "Hz"$.
]

== Câu b: Lấy mẫu tại một nửa Nyquist rate

#noindent[
  Một nửa Nyquist rate là:
]

$ F_s = F_"Nyq" / 2 = 8 / 2 = 4 "Hz" $

#noindent[
  Dải Nyquist lúc này là:
]

$
  -F_s / 2 <= F_"rec" <= F_s / 2
  => -2 "Hz" <= F_"rec" <= 2 "Hz"
$

#noindent[
  Xét từng thành phần:
]

#figure(
  table(
    columns: (3.6cm, 3.5cm, 1fr),
    inset: 5pt,
    stroke: 0.45pt,
    [#cellhead[Thành phần gốc]],
    [#cellhead[Tần số sau lấy mẫu]],
    [#cellhead[Đóng góp trong tín hiệu khôi phục]],

    [$4$], [$0 "Hz"$], [#cell[$4$]],
    [$2 cos(2 pi t)$], [$1 "Hz"$], [#cell[$2 cos(2 pi t)$]],
    [$6 cos(8 pi t)$], [$4 - 1 dot 4 = 0 "Hz"$], [#cell[$6 cos(0) = 6$]],
  ),
  kind: table,
  caption: [Alias của các thành phần khi $F_s = 4 "Hz"$],
)

#noindent[
  Thành phần $6 cos(8 pi t)$ có tần số đúng bằng $F_s$, nên tại thời điểm lấy mẫu $t = n / 4$:
]

$
  6 cos(8 pi dot n / 4) & = 6 cos(2 pi n) \
                        & = 6
$

#noindent[
  Vì vậy thành phần $4 "Hz"$ alias về DC. Thành phần $1 "Hz"$ vẫn nằm trong dải Nyquist, nên giữ nguyên.
]

#answer[
  $ x_0(t) = 4 + 6 + 2 cos(2 pi t) = 10 + 2 cos(2 pi t) $
]

= BÀI 3

#statement[
  Cho tín hiệu tương tự $x(t) = 4 sin(2 pi t) - 2 sin(6 pi t) + 4 sin(12 pi t)$, với $t$ tính bằng mili giây. Tín hiệu được lấy mẫu tại $F_s = 5 "kHz"$. Tìm tín hiệu alias của $x(t)$. Lặp lại khi lấy mẫu tại $F_s = 10 "kHz"$.
]

== Bước 1: Đọc đúng đơn vị của biến thời gian

#noindent[
  Vì $t$ trong đề tính bằng mili giây, một chu kỳ trên một mili giây tương ứng với $1 "kHz"$. Do đó:
]

$
                       sin(2 pi t) & => F_1 = 1 "kHz" \
   sin(6 pi t) = sin(2 pi dot 3 t) & => F_2 = 3 "kHz" \
  sin(12 pi t) = sin(2 pi dot 6 t) & => F_3 = 6 "kHz"
$

== Trường hợp 1: $F_s = 5 "kHz"$

#noindent[
  Chu kỳ lấy mẫu là $T_s = 1 / F_s = 0.2 "ms"$. Dải Nyquist là:
]

$
  -F_s / 2 <= F_"rec" <= F_s / 2
  => -2.5 "kHz" <= F_"rec" <= 2.5 "kHz"
$

#noindent[
  Tần số alias của từng thành phần:
]

$
  F_1 & = 1 "kHz" => F_"rec,1" = 1 "kHz" \
  F_2 & = 3 "kHz" => F_"rec,2" = 3 - 5 = -2 "kHz" \
  F_3 & = 6 "kHz" => F_"rec,3" = 6 - 5 = 1 "kHz"
$

#noindent[
  Thành phần $3 "kHz"$ là sin nên cần giữ dấu của tần số âm:
]

$
  -2 sin(2 pi dot 3 t) & => -2 sin(2 pi dot (-2) t) \
                       & = -2 dot (- sin(4 pi t)) \
                       & = 2 sin(4 pi t)
$

#noindent[
  Thành phần $6 "kHz"$ alias về $1 "kHz"$:
]

$
  4 sin(2 pi dot 6 t) & => 4 sin(2 pi dot 1 t) \
                      & = 4 sin(2 pi t)
$

#noindent[
  Gộp với thành phần $1 "kHz"$ ban đầu:
]

$
  x_0(t) & = 4 sin(2 pi t) + 2 sin(4 pi t) + 4 sin(2 pi t) \
         & = 8 sin(2 pi t) + 2 sin(4 pi t)
$

#answer[
  Khi $F_s = 5 "kHz"$ và $t$ vẫn tính bằng mili giây:

  $ x_0(t) = 8 sin(2 pi t) + 2 sin(4 pi t) $
]

== Trường hợp 2: $F_s = 10 "kHz"$

#noindent[
  Chu kỳ lấy mẫu là $T_s = 1 / F_s = 0.1 "ms"$. Dải Nyquist là:
]

$ -5 "kHz" <= F_"rec" <= 5 "kHz" $

#noindent[
  Hai thành phần $1 "kHz"$ và $3 "kHz"$ nằm trong dải Nyquist, nên không bị alias. Thành phần $6 "kHz"$ vượt quá $5 "kHz"$:
]

$ F_3 = 6 "kHz" => F_"rec,3" = 6 - 10 = -4 "kHz" $

#noindent[
  Do đó thành phần $6 "kHz"$ được khôi phục thành một sin $4 "kHz"$ đảo pha:
]

$
  4 sin(2 pi dot 6 t) & => 4 sin(2 pi dot (-4) t) \
                      & = -4 sin(8 pi t)
$

#answer[
  Khi $F_s = 10 "kHz"$ và $t$ vẫn tính bằng mili giây:

  $ x_0(t) = 4 sin(2 pi t) - 2 sin(6 pi t) - 4 sin(8 pi t) $
]

= TÓM TẮT ĐÁP ÁN

#figure(
  table(
    columns: (2.5cm, 1fr),
    inset: 5pt,
    stroke: 0.45pt,
    [#cellhead[Câu]], [#cellhead[Đáp án]],
    [1a], [#cell[$x_0(t) = - sin(40 pi t)$]],
    [1b], [#cell[$x_0(t) = sin(200 pi t)$]],
    [2a], [#cell[$F_"Nyq" = 8 "Hz"$; tần số lớn nhất $F_M = 4 "Hz"$.]],
    [2b], [#cell[$x_0(t) = 10 + 2 cos(2 pi t)$]],
    [3a],
    [#cell[Khi $F_s = 5 "kHz"$: $x_0(t) = 8 sin(2 pi t) + 2 sin(4 pi t)$, với $t$ tính bằng mili giây.]],

    [3b],
    [#cell[Khi $F_s = 10 "kHz"$: $x_0(t) = 4 sin(2 pi t) - 2 sin(6 pi t) - 4 sin(8 pi t)$, với $t$ tính bằng mili giây.]],
  ),
  kind: table,
  caption: [Tóm tắt kết quả cuối cùng],
)
