# 实验报告构建：make pdf
#
#   make        等价于 make pdf，只在 report.md 更新后才重新编译
#   make clean  删掉生成的 PDF
#
# 字体可以用变量覆盖，例如在 Linux 上：
#   make pdf CJK_FONT="Noto Sans CJK SC" MONO_FONT="DejaVu Sans Mono"

PANDOC    ?= pandoc
SRC       ?= report.md
PDF       ?= report.pdf
CJK_FONT  ?= Songti SC
MAIN_FONT ?= Anthropic Serif Display
MONO_FONT ?= JetBrains Mono
# Anthropic Serif 本机只装了 Light 一个字重（没有粗体），所以把同一个文件同时
# 指给 UprightFont 和 BoldFont，再用 fontspec 的伪粗体把标题和加粗文字描粗。
# 路径写死为本机字体目录，换机器时可用 make pdf MAIN_OPTS= 关掉。
MAIN_OPTS ?= Path=/Users/ethan/Library/Fonts/,UprightFont=AnthropicSerif-Display-Light-Static.otf,BoldFont=AnthropicSerif-Display-Light-Static.otf,BoldFeatures={FakeBold=3}
MARGIN    ?= 2.2cm
FONTSIZE  ?= 10pt
# 行距倍数。中文正文一般比英文需要更松一点，1.25 接近 Word 的"1.3 倍行距"
LINESTRETCH ?= 1.25

PANDOC_FLAGS = \
	--pdf-engine=xelatex \
	-V CJKmainfont="$(CJK_FONT)" \
	-V mainfont="$(MAIN_FONT)" \
	$(if $(MAIN_OPTS),-V "mainfontoptions=$(MAIN_OPTS)") \
	-V monofont="$(MONO_FONT)" \
	-V geometry:margin=$(MARGIN) \
	-V fontsize=$(FONTSIZE) \
	-V linestretch=$(LINESTRETCH)

.PHONY: all pdf clean check

all: pdf

pdf: $(PDF)

$(PDF): $(SRC) Makefile
	@command -v $(PANDOC) >/dev/null 2>&1 || { echo "错误：找不到 pandoc"; exit 1; }
	$(PANDOC) $(SRC) -o $@ $(PANDOC_FLAGS)
	@echo "已生成 $@"

check: $(SRC)
	@command -v $(PANDOC) >/dev/null 2>&1 || { echo "错误：找不到 pandoc"; exit 1; }
	@$(PANDOC) $(SRC) -o /dev/null $(PANDOC_FLAGS) 2>&1 | grep -i "missing character" \
		&& echo "注意：上面这些字符在 PDF 里会显示为空白" || echo "字体检查通过，无缺字"

clean:
	rm -f $(PDF)
	@echo "已删除 $(PDF)"
