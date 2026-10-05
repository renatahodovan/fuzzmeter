// Copyright (c) 2026 Renata Hodovan, Akos Kiss.
//
// Licensed under the BSD 3-Clause License
// <LICENSE.rst or https://opensource.org/licenses/BSD-3-Clause>.
// This file may not be copied, modified, or distributed except
// according to those terms.

// Parses the whole input as one JSON document, unlike the fuzz target of JsonCpp, which
// takes its reader settings from the first four bytes of the input, so that every fuzzer
// gets the same reader and the grammar fuzzers can produce the inputs. The settings
// enable the relaxed features of the reader, which the grammar of the benchmark covers.

#include <json/json.h>

#include <cstddef>
#include <cstdint>
#include <memory>

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
  Json::CharReaderBuilder builder;
  builder.settings_["allowComments"] = true;
  builder.settings_["collectComments"] = true;
  builder.settings_["allowTrailingCommas"] = true;
  builder.settings_["allowDroppedNullPlaceholders"] = true;
  builder.settings_["allowNumericKeys"] = true;
  builder.settings_["allowSingleQuotes"] = true;
  builder.settings_["allowSpecialFloats"] = true;
  builder.settings_["skipBom"] = true;
  std::unique_ptr<Json::CharReader> reader(builder.newCharReader());

  Json::Value root;
  const auto text = reinterpret_cast<const char*>(data);
  try {
    reader->parse(text, text + size, &root, nullptr);
  } catch (const Json::Exception&) {
  }
  return 0;
}
