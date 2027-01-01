TYPST ?= typst
OUT   ?= build/resume.pdf

.PHONY: all validate strict merge pdf watch clean

all: validate pdf

validate:
	python3 scripts/validate.py

strict:
	python3 scripts/validate.py --strict

# resume.json + the optional private overlay -> build/resume.data.json
merge:
	python3 scripts/merge.py

pdf: merge
	$(TYPST) compile --root . templates/resume.typ $(OUT)
	@echo "built $(OUT)"

# Rebuilds on every save. Re-run `make merge` after editing resume.json.
watch: merge
	$(TYPST) watch --root . templates/resume.typ $(OUT)

clean:
	rm -rf build
