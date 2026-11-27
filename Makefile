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
CJK_FONT  ?= PingFang SC
MAIN_FONT ?= Helvetica
MONO_FONT ?= Menlo
MARGIN    ?= 2.2cm
FONTSIZE  ?= 10pt

PANDOC_FLAGS = \
	--pdf-engine=xelatex \
	-V CJKmainfont="$(CJK_FONT)" \
	-V mainfont="$(MAIN_FONT)" \
	-V monofont="$(MONO_FONT)" \
	-V geometry:margin=$(MARGIN) \
	-V fontsize=$(FONTSIZE)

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
