# LaTeX Makefile for report generation
# Usage: make (or make pdf) - compile PDF
#        make clean - remove auxiliary files
#        make cleanall - remove auxiliary files and PDF

MAIN = main
TEX = $(MAIN).tex
PDF = $(MAIN).pdf

# LaTeX compiler
LATEX = pdflatex
LATEXFLAGS = -interaction=nonstopmode -halt-on-error

# Bibliography processor
BIBTEX = bibtex

.PHONY: all pdf clean cleanall

# Default target
all: pdf

# Find all .tex files in include directory
INCLUDE_TEX = $(wildcard include/*.tex)

# Compile PDF
pdf: $(PDF)

$(PDF): $(TEX) $(INCLUDE_TEX) references.bib
	@echo "Running pdflatex (first pass)..."
	$(LATEX) $(LATEXFLAGS) $(MAIN) || (echo "Compilation failed!" && exit 1)
	@if [ -f $(MAIN).aux ] && grep -q "bibdata" $(MAIN).aux; then \
		echo "Running bibtex..."; \
		$(BIBTEX) $(MAIN) || true; \
		echo "Running pdflatex (second pass)..."; \
		$(LATEX) $(LATEXFLAGS) $(MAIN) || (echo "Compilation failed!" && exit 1); \
	fi
	@echo "Running pdflatex (final pass for cross-references)..."
	$(LATEX) $(LATEXFLAGS) $(MAIN) || (echo "Compilation failed!" && exit 1)
	@echo "PDF generated: $(PDF)"

# Quick compile (single pass, no bibliography)
quick:
	$(LATEX) $(LATEXFLAGS) $(MAIN)

# Clean auxiliary files
clean:
	@echo "Cleaning auxiliary files..."
	rm -f $(MAIN).aux $(MAIN).log $(MAIN).out $(MAIN).toc
	rm -f $(MAIN).lof $(MAIN).lot $(MAIN).bbl $(MAIN).blg
	rm -f $(MAIN).synctex.gz $(MAIN).fls $(MAIN).fdb_latexmk
	rm -f $(MAIN).nav $(MAIN).snm $(MAIN).vrb
	@echo "Clean complete."

# Clean everything including PDF
cleanall: clean
	@echo "Removing PDF..."
	rm -f $(PDF)
	@echo "Clean all complete."

# Help
help:
	@echo "Available targets:"
	@echo "  make or make pdf  - Compile PDF (full process with bibliography)"
	@echo "  make quick        - Quick compile (single pass, no bibliography)"
	@echo "  make clean        - Remove auxiliary files"
	@echo "  make cleanall     - Remove auxiliary files and PDF"
	@echo "  make help         - Show this help message"

