.PHONY: all pdf html clean serve

SOURCE=./content/*.adoc
DESTINATION=dist
TEMPLATES=templates

all: html

pdf:
	asciidoctor-pdf -D ${DESTINATION}/pdf/ ${SOURCE}

html:
	ruby build.rb

clean:
	ruby build.rb clean

serve: html
	ruby serve.rb
