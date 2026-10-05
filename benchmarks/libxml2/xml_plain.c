// Copyright (c) 2026 Renata Hodovan, Akos Kiss.
//
// Licensed under the BSD 3-Clause License
// <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
// This file may not be copied, modified, or distributed except
// according to those terms.

// Processes the whole input as one XML document, unlike the libxml2 fuzz targets, which expect
// their own input format with option bytes and extra entities, so that grammar fuzzers can produce
// the inputs. As the options cannot come from the input, the document goes through the main
// processing steps of the library one after the other: it is parsed into a tree with its internal
// DTD and XIncludes, validated, serialized in several forms and canonicalized. The original input
// is parsed strictly as a W3C XML Schema and as a RELAX NG schema, each of which validates the
// document; then the push parser parses it again in small chunks, and the reader streams it. No
// external resource is ever loaded.

#include <stddef.h>
#include <stdint.h>

#include <libxml/c14n.h>
#include <libxml/parser.h>
#include <libxml/relaxng.h>
#include <libxml/tree.h>
#include <libxml/valid.h>
#include <libxml/xinclude.h>
#include <libxml/xmlerror.h>
#include <libxml/xmlreader.h>
#include <libxml/xmlschemas.h>

#define OPTIONS (XML_PARSE_NONET | XML_PARSE_RECOVER | XML_PARSE_NOENT | XML_PARSE_DTDLOAD | XML_PARSE_DTDATTR | \
                 XML_PARSE_XINCLUDE | XML_PARSE_NOERROR | XML_PARSE_NOWARNING)
#define PUSH_CHUNK 64

static void ignore_error(void *ctx, const char *msg, ...) {
    (void)ctx;
    (void)msg;
}

static void ignore_structured_error(void *ctx, const xmlError *error) {
    (void)ctx;
    (void)error;
}

static xmlParserInputPtr load_nothing(const char *url, const char *id, xmlParserCtxtPtr ctxt) {
    (void)url;
    (void)id;
    (void)ctxt;
    return NULL;
}

static void dump(xmlDocPtr doc) {
    static const char *const encodings[] = {"UTF-8", "UTF-16", "ISO-8859-1"};
    for (size_t i = 0; i < sizeof(encodings) / sizeof(encodings[0]); i++) {
        xmlChar *out = NULL;
        int size = 0;
        xmlDocDumpFormatMemoryEnc(doc, &out, &size, encodings[i], (int)i % 2);
        xmlFree(out);
    }
}

static void canonicalize(xmlDocPtr doc) {
    static const int modes[] = {XML_C14N_1_0, XML_C14N_EXCLUSIVE_1_0, XML_C14N_1_1};
    for (size_t i = 0; i < sizeof(modes) / sizeof(modes[0]); i++) {
        xmlChar *out = NULL;
        xmlC14NDocDumpMemory(doc, NULL, modes[i], NULL, (int)i % 2, &out);
        xmlFree(out);
    }
}

static void schemas(xmlDocPtr doc, const uint8_t *data, size_t size) {
    xmlSchemaParserCtxtPtr xsd_ctxt = xmlSchemaNewMemParserCtxt((const char *)data, (int)size);
    if (xsd_ctxt != NULL) {
        xmlSchemaPtr xsd = xmlSchemaParse(xsd_ctxt);
        if (xsd != NULL) {
            xmlSchemaValidCtxtPtr valid = xmlSchemaNewValidCtxt(xsd);
            if (valid != NULL) {
                xmlSchemaValidateDoc(valid, doc);
                xmlSchemaFreeValidCtxt(valid);
            }
            xmlSchemaFree(xsd);
        }
        xmlSchemaFreeParserCtxt(xsd_ctxt);
    }

    xmlRelaxNGParserCtxtPtr rng_ctxt = xmlRelaxNGNewMemParserCtxt((const char *)data, (int)size);
    if (rng_ctxt != NULL) {
        xmlRelaxNGPtr rng = xmlRelaxNGParse(rng_ctxt);
        if (rng != NULL) {
            xmlRelaxNGValidCtxtPtr valid = xmlRelaxNGNewValidCtxt(rng);
            if (valid != NULL) {
                xmlRelaxNGValidateDoc(valid, doc);
                xmlRelaxNGFreeValidCtxt(valid);
            }
            xmlRelaxNGFree(rng);
        }
        xmlRelaxNGFreeParserCtxt(rng_ctxt);
    }
}

int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
    if (size > INT32_MAX) {
        return 0;
    }

    static int initialized = 0;
    if (!initialized) {
        xmlInitParser();
        xmlSetGenericErrorFunc(NULL, ignore_error);
        xmlSetStructuredErrorFunc(NULL, ignore_structured_error);
        xmlSetExternalEntityLoader(load_nothing);
        initialized = 1;
    }

    xmlDocPtr doc = xmlReadMemory((const char *)data, (int)size, NULL, NULL, OPTIONS);
    if (doc != NULL) {
        xmlXIncludeProcessFlags(doc, OPTIONS);
        xmlValidCtxtPtr valid = xmlNewValidCtxt();
        if (valid != NULL) {
            xmlValidateDocument(valid, doc);
            xmlFreeValidCtxt(valid);
        }
        dump(doc);
        canonicalize(doc);
        schemas(doc, data, size);
        xmlFreeDoc(doc);
    }

    xmlParserCtxtPtr push = xmlCreatePushParserCtxt(NULL, NULL, NULL, 0, NULL);
    if (push != NULL) {
        xmlCtxtUseOptions(push, OPTIONS & ~XML_PARSE_RECOVER);
        for (size_t offset = 0; offset < size; offset += PUSH_CHUNK) {
            size_t chunk = size - offset < PUSH_CHUNK ? size - offset : PUSH_CHUNK;
            if (xmlParseChunk(push, (const char *)data + offset, (int)chunk, 0) != 0) {
                break;
            }
        }
        xmlParseChunk(push, NULL, 0, 1);
        xmlFreeDoc(push->myDoc);
        xmlFreeParserCtxt(push);
    }

    xmlTextReaderPtr reader = xmlReaderForMemory((const char *)data, (int)size, NULL, NULL, OPTIONS | XML_PARSE_DTDVALID);
    if (reader != NULL) {
        while (xmlTextReaderRead(reader) == 1) {
        }
        xmlFreeTextReader(reader);
    }
    return 0;
}
