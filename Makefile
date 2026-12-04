SHELL = /bin/bash

PRESTON_VERSION = $(preston version)

HEAD = $(preston head --algo md5)

TRACK_DATE = $(preston head --algo md5 | preston cat | grep startedAtTime | head -1 | grep -Eo '[0-9]{4}-[0-9]{2}-[0-9]{2}')

all: dist/trait.tsv dist/term.tsv dist/taxon.tsv dist/reference.tsv

clean:
	rm -rf data/ dist/ tmp/

HEAD: README.md
	preston track --algo md5 "https://zenodo.org/api/communities/traitbank"
	# retrieve files associated with traitbank deposits
	preston verify --algo md5 --remote https://zenodo.org
	preston head --algo md5 > HEAD
	echo -e "\n## Provenance\n\nRunning \n\`\`\`bash\npreston cat $(HEAD)\n\`\`\`\n on $(TRACK_DATE) using preston v$(PRESTON_VERSION) produced:\n\n\`\`\` " >> README.md
	preston head --algo md5 | preston cat | grep hasVersion >> README.md
	echo -e "\`\`\`\n" >> README.md

dist/trait.json: HEAD
	mkdir -p dist
	cat HEAD | preston cat \
	  | grep hasVersion \
	  | grep -v terms \
	  | grep -v tbHierarchy \
	  | grep -v references \
	  | grep -E "^<https://zenodo.org/(api/){0,1}records/.*" \
	  | sed -E 's|^(<https://zenodo.org/(api/){0,1}records/)([0-9]+)(.*)(hash://md5/[a-f0-9]{32}).*|{ "tb:resourceUrl": "https://doi.org/10.5281/zenodo.\3", "tb:resourceID": "\5" }|g' \
	  | sort | uniq \
	  > dist/trait-files.json
	  cat dist/trait-files.json \
	  | jq --raw-output '.["tb:resourceID"]' \
	  | xargs -I{} bash -c "preston cat {} | mlr --itsvlite --ojsonl --no-auto-unflatten cat | jq -c '. += {\"tb:resourceID\" : \"{}\" }'" \
	  > dist/trait.json.tmp
	  cat dist/trait.json.tmp \
	  | mlr --ijsonl --ojsonl join -j 'tb:resourceID' -f dist/trait-files.json \
	  > dist/trait.json
	  rm dist/trait.json.tmp

dist/trait.tsv: dist/trait.json json2tsv.jq
	cat header.json | jq --raw-output '. | @tsv' > dist/trait.tsv
	cat dist/trait.json | jq --raw-output -f json2tsv.jq >> dist/trait.tsv

dist/term.tsv: HEAD
	cat HEAD | preston cat | grep hasVersion | grep terms | preston cat > dist/term.tsv

dist/taxon.tsv: HEAD
	cat HEAD | preston cat | grep hasVersion | grep tbHierarchy | preston cat > dist/taxon.tsv

dist/reference.tsv: HEAD
	cat HEAD | preston cat | grep hasVersion | grep references | preston cat > dist/reference.tsv

