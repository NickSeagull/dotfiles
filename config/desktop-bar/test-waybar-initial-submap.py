"""Compile the patched Submap methods against a fake IPC and dispatcher.

Usage: python3 config/desktop-bar/test-waybar-initial-submap.py PATCHED_WAYBAR_SOURCE
This exercises module state, not GTK rendering or the real Hyprland socket.
"""

import pathlib
import subprocess
import sys
import tempfile

source = pathlib.Path(sys.argv[1]) / "src/modules/hyprland/submap.cpp"
methods = source.read_text().split("void Submap::initializeSubmap()", 1)[1]
methods = "void Submap::initializeSubmap()" + methods.split("}  // namespace", 1)[0]

fixture = r'''
#include <cassert>
#include <functional>
#include <mutex>
#include <optional>
#include <stdexcept>
#include <string>
#include <unordered_map>

namespace Json {
struct Value {
  std::optional<std::string> text;
  bool isString() const { return text.has_value(); }
  std::string asString() const { return text.value(); }
};
}
namespace spdlog {
void debug(auto...) {}
void warn(auto...) {}
}
struct Submap {
  void initializeSubmap();
  void setSubmap(const std::string&);
  void onEvent(const std::string&);
  std::mutex mutex_;
  std::string submap_, icon_, default_submap_ = "Default";
  bool received_submap_event_ = false, always_on_ = false;
  std::unordered_map<std::string, std::string> icons_{{"desktop", "Escritorio"},
                                                     {"resize", "Redimensionar"}};
  struct { void emit() {} } dp;
  struct {
    std::function<Json::Value()> query;
    Json::Value getSocket1JsonReply(const std::string& request) {
      assert(request == "submap");
      return query();
    }
  } m_ipc;
};
'''

cases = r'''
int main() {
  for (const std::string name : {"default", "desktop", "resize"}) {
    Submap bar;
    bar.m_ipc.query = [&] { return Json::Value{name}; };
    bar.initializeSubmap();
    assert(bar.submap_ == (name == "default" ? "" : name));
    assert(bar.icon_ == (name == "default" ? "" : bar.icons_.at(name)));
    bar.onEvent("submap>>");
    assert(bar.submap_.empty() && bar.icon_.empty());
  }
  for (const bool malformed : {false, true}) {
    Submap bar;
    bar.m_ipc.query = [&]() -> Json::Value {
      if (malformed) throw std::runtime_error("invalid JSON");
      return {};
    };
    bar.initializeSubmap();
    assert(bar.submap_.empty() && bar.icon_.empty());
    bar.onEvent("submap>>resize");
    assert(bar.submap_ == "resize" && bar.icon_ == "Redimensionar");
  }
  for (const std::string event : {"", "resize"}) {
    Submap bar;
    bar.m_ipc.query = [&] {
      bar.onEvent("submap>>" + event);
      return Json::Value{"desktop"};
    };
    bar.initializeSubmap();
    assert(bar.submap_ == event);
    assert(bar.icon_ == (event.empty() ? "" : "Redimensionar"));
  }
}
'''

with tempfile.TemporaryDirectory() as tmp:
    cpp = pathlib.Path(tmp) / "test-submap.cpp"
    exe = pathlib.Path(tmp) / "test-submap"
    cpp.write_text(fixture + methods + cases)
    subprocess.run(["c++", "-std=c++20", "-Wall", "-Wextra", str(cpp), "-o", str(exe)], check=True)
    subprocess.run([exe], check=True)
