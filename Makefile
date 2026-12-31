SHELL = /bin/bash

all: dist/HEAD dist/trait.tsv dist/term.tsv dist/taxon.tsv dist/source.tsv dist/README.md

clean:
	rm -rf data/ dist/ tmp/

dist/README.md: dist/trait.tsv dist/term.tsv dist/taxon.tsv dist/source.tsv
	cat static/README.md > dist/README.md
	
	echo -e "\n## Files\n\n" >> dist/README.md
	echo -e "\n### MD5 Signatures\n\n" >> dist/README.md
	echo "\`\`\`" >> dist/README.md	
	md5sum dist/* | grep -v README.md | sed 's+^+hash://md5/+g' | sed 's+dist/++g' >> dist/README.md
	echo "\`\`\`" >> dist/README.md	
	echo -e "\n### SHA256 Signatures\n\n" >> dist/README.md
	echo "\`\`\`" >> dist/README.md	
	sha256sum dist/* | grep -v README.md | sed 's+^+hash://sha256/+g' | sed 's+dist/++g' >> dist/README.md 
	echo "\`\`\`" >> dist/README.md
	# table summaries 
	echo -e "\n### trait.tsv\n\`\`\`json" >> dist/README.md 
	duckdb -json -c "select column_name, column_type, min, max, approx_unique, count, null_percentage from (SUMMARIZE 'dist/trait.tsv') order by column_name DESC" | jq . >> dist/README.md
	echo -e "\`\`\`\n#### example trait record\n\n\`\`\`json" >> dist/README.md
	duckdb -json -c "select * from 'dist/trait.tsv' LIMIT 1" | jq . >> dist/README.md
	
	echo -e "\`\`\`\n### term.tsv\n\`\`\`json" >> dist/README.md 
	duckdb -json -c "select column_name, column_type, min, max, approx_unique, count, null_percentage from (SUMMARIZE 'dist/term.tsv') order by column_name DESC" | jq . >> dist/README.md
	echo -e "\`\`\`\n#### example term record\n\n\`\`\`json" >> dist/README.md
	duckdb -json -c "select * from 'dist/term.tsv' LIMIT 1" | jq . >> dist/README.md
	
	echo -e "\`\`\`\n### taxon.tsv\n\`\`\`json" >> dist/README.md 
	duckdb -json -c "select column_name, column_type, min, max, approx_unique, count, null_percentage from (SUMMARIZE 'dist/taxon.parquet') order by column_name DESC" | jq . >> dist/README.md
	
	echo -e "\`\`\`\n#### example taxon record\n\n\`\`\`json" >> dist/README.md
	duckdb -json -c "select * from 'dist/taxon.parquet' LIMIT 1" | jq . >> dist/README.md
	
	echo -e "\`\`\`\n### source.tsv\n\`\`\`json" >> dist/README.md 
	duckdb -json -c "select column_name, column_type, min, max, approx_unique, count, null_percentage from (SUMMARIZE 'dist/source.tsv') order by column_name DESC" | jq . >> dist/README.md
	
	echo -e "\`\`\`\n#### example source record\n\n\`\`\`json" >> dist/README.md
	duckdb -json -c "select * from 'dist/source.tsv' LIMIT 1" | jq . >> dist/README.md
	
	# record provenance in README.md
	echo -e "\`\`\`\n## Provenance\n\nOrigin of this traitbank dataset is available via version " >> dist/README.md
	cat dist/HEAD >> dist/README.md
	echo -e "\n and their associated provenance log\n\`\`\`" >> dist/README.md
	preston ls --algo md5 >> dist/README.md
	echo -e "\n\`\`\`" >> dist/README.md

dist/HEAD:
	mkdir -p dist
	preston track --algo md5 "https://zenodo.org/api/communities/traitbank"
	# retrieve files associated with traitbank deposits
	preston verify --algo md5 --remote https://zenodo.org
	preston head --algo md5 > dist/HEAD
	cp -r data dist/

dist/trait.json: dist/HEAD
	mkdir -p dist
	cat dist/HEAD | preston cat \
	  | grep hasVersion \
	  | grep -E "[Tt]rait[s]{0,1}.tsv.gz" \
	  | grep -E "^<https://zenodo.org/(api/){0,1}records/.*" \
	  | sed -E 's|^(<https://zenodo.org/(api/){0,1}records/)([0-9]+)(.*)(hash://md5/[a-f0-9]{32}).*|{ "resourceUrl": "https://doi.org/10.5281/zenodo.\3", "resourceID": "\5" }|g' \
	  | sort | uniq \
	  > dist/trait-files.json
	  cat dist/trait-files.json \
	  | jq --raw-output '.["resourceID"]' \
	  | xargs -I{} bash -c "preston cat {} | gunzip | sed -f static/trait-patches.sed | grep -vPf static/trait-excludes.grep | mlr --itsvlite --ojsonl --jvquoteall --no-auto-unflatten cat | jq -c '. += {\"resourceID\" : \"{}\" }'" | jq -c '.taxonKey |= split("|")' \
	  > dist/trait.json.tmp
	  cat dist/trait.json.tmp \
	  | mlr --ijsonl --ojsonl join -j 'resourceID' -f dist/trait-files.json \
	  > dist/trait.json
	  rm dist/trait.json.tmp
	# support non-standard trait file publications for now 
	# https://github.com/traitbank/traitbank/issues/9
	cat dist/HEAD | preston cat \
	  | grep hasVersion \
	  | grep -E "[Tt]rait[s]{0,1}.tsv[^.]" \
	  | grep -E "^<https://zenodo.org/(api/){0,1}records/.*" \
	  | sed -E 's|^(<https://zenodo.org/(api/){0,1}records/)([0-9]+)(.*)(hash://md5/[a-f0-9]{32}).*|{ "resourceUrl": "https://doi.org/10.5281/zenodo.\3", "resourceID": "\5" }|g' \
	  | sort | uniq \
	  > dist/trait-files-non-gzip.json
	  cat dist/trait-files-non-gzip.json >> dist/trait-files.json
	  cat dist/trait-files-non-gzip.json \
	  | jq --raw-output '.["resourceID"]' \
	  | xargs -I{} bash -c "preston cat {} | sed -f static/trait-patches.sed | grep -vPf static/trait-excludes.grep | mlr --itsvlite --ojsonl --jvquoteall --no-auto-unflatten cat | jq -c '. += {\"resourceID\" : \"{}\" }'" | jq -c '.taxonKey |= split("|")' \
	  > dist/trait.json.tmp
	  cat dist/trait.json.tmp \
	  | mlr --ijsonl --ojsonl join -j 'resourceID' -f dist/trait-files-non-gzip.json \
	  >> dist/trait.json
	  rm dist/trait.json.tmp

dist/trait.tsv: dist/trait.json json2tsv.jq
	cat header.json | jq --raw-output '. | @tsv' > dist/trait.tsv
	cat dist/trait.json | jq --raw-output -f json2tsv.jq >> dist/trait.tsv

dist/term.tsv: dist/HEAD
	cat dist/HEAD | preston cat | grep hasVersion | grep terms | preston cat > dist/term.tsv

dist/taxon.tsv: dist/HEAD
	cat dist/HEAD | preston cat | grep hasVersion | grep tbHierarchy | preston cat > dist/taxon.tsv
	cat dist/taxon.tsv | grep -v "^A:" > dist/taxon-patched.tsv
	duckdb -c "COPY (SELECT * FROM read_csv('dist/taxon-patched.tsv', sample_size=-1)) TO 'dist/taxon.parquet'" 

dist/source.tsv: dist/HEAD
	cat dist/HEAD | preston cat | grep hasVersion | grep source.tsv.gz | preston cat | gunzip > dist/source.tsv

