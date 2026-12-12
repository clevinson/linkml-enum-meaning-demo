VENV := .venv
BIN  := $(VENV)/bin
OUT  := generated

all: $(OUT)/data.ttl $(OUT)/data.json $(OUT)/context.jsonld $(OUT)/data.expanded.jsonld

$(BIN)/linkml-convert:
	python3 -m venv $(VENV)
	$(BIN)/pip install -q linkml pyld

# RDF (rdflib dumper)
$(OUT)/data.ttl: schema.yaml data.yaml | $(BIN)/linkml-convert
	@mkdir -p $(OUT)
	$(BIN)/linkml-convert -s schema.yaml -C Product data.yaml -o $@

# JSON (json dumper)
$(OUT)/data.json: schema.yaml data.yaml | $(BIN)/linkml-convert
	@mkdir -p $(OUT)
	$(BIN)/linkml-convert -s schema.yaml -C Product data.yaml -o $@

# JSON-LD context
$(OUT)/context.jsonld: schema.yaml | $(BIN)/linkml-convert
	@mkdir -p $(OUT)
	$(BIN)/gen-jsonld-context --no-metadata schema.yaml > $@

# data.json + context.jsonld, expanded with pyld
$(OUT)/data.expanded.jsonld: $(OUT)/data.json $(OUT)/context.jsonld
	$(BIN)/python -c 'import json,sys; from pyld import jsonld; d=json.load(open(sys.argv[1])); d["@context"]=json.load(open(sys.argv[2]))["@context"]; print(json.dumps(jsonld.expand(d), indent=2))' $^ > $@

clean:
	rm -rf $(OUT)

.PHONY: all clean
