return {
  "IstiCusi/Clective.nvim",
  name = "clective",
  main = "clective",
  ft = { "c", "cpp" },

  dependencies = {
    "hrsh7th/nvim-cmp",
  },

  opts = {
    default_profile = "project",
    map_gf = false, -- registered centrally by keymaps.lua
    build_dirs = { "build" },

    profiles = {
      ["native-c"] = {
        label = "Linux C (GCC)",
        language = "c",
        compiler = "gcc",
        discover = true,
      },

      ["native-cpp"] = {
        label = "Linux C++ (G++)",
        language = "cpp",
        compiler = "g++",
        discover = true,
      },

      ["amiga-c"] = {
        label = "Amiga C",
        language = "c",
        build = "ignore",
        system_headers = false,
        include_dirs = {
          "~/Development/codesnips/amiga/include",
        },
      },

      ["NDK3.5-c"] = {
        label = "Amiga NDK 3.5 · C",
        language = "c",
        build = "ignore",
        system_headers = false,
        include_dirs = {
          "~/Development/codesnips/amiga/AmigaDevCD/NDK/NDK_3.5/Include/include_h",
        },
      },

      c64 = {
        label = "C64 · Oscar64 C",
        language = "c",
        build = "ignore",
        system_headers = false,
        include_dirs = {
          "~/Development/lang/C64-oscar64/include",
        },
      },
    },
  },
}
