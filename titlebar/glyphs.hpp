#pragma once
// Avela's additions to hyprbars: the program icon in front of the title, and thin drawn signs for the buttons.
#include <hyprland/src/render/Renderer.hpp>
#include <hyprgraphics/image/Image.hpp>
#include <cairo/cairo.h>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <string>
#include <unordered_map>

namespace Avela {
    // "min", "max" and "close" are drawn; every other name stays text
    inline SP<Render::ITexture> sign(const std::string& name, const CHyprColor& c, int px) {
        if (name != "min" && name != "max" && name != "close")
            return nullptr;
        auto* s = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, px, px);
        auto* k = cairo_create(s);
        cairo_scale(k, px / 18.0, px / 18.0);
        cairo_set_source_rgba(k, c.r, c.g, c.b, c.a);
        cairo_set_line_width(k, 1.15);
        if (name == "close") {
            cairo_move_to(k, 4.5, 4.5);
            cairo_line_to(k, 13.5, 13.5);
            cairo_move_to(k, 13.5, 4.5);
            cairo_line_to(k, 4.5, 13.5);
        } else {
            const double a = name == "min" ? 6.5 : 11.5, b = name == "min" ? 11.5 : 6.5;
            cairo_move_to(k, 4, a);
            cairo_line_to(k, 9, b);
            cairo_line_to(k, 14, a);
        }
        cairo_stroke(k);
        cairo_destroy(k);
        cairo_surface_flush(s);
        auto t = g_pHyprRenderer->createTexture(s);
        cairo_surface_destroy(s);
        return t;
    }

    // the icon file of a program, looked up once
    inline std::string iconFile(const std::string& app) {
        static std::unordered_map<std::string, std::string> known;
        if (const auto it = known.find(app); it != known.end())
            return it->second;
        const char*       h     = getenv("HOME");
        const std::string local = std::string(h ? h : "") + "/.local/share", sys = "/usr/share";
        std::string       icon  = app;
        bool              own   = false;      // named in the program's own entry; a window may call itself anything
        std::error_code   ec;
        if (app.find('/') == std::string::npos)
            for (const auto& d : {local, sys}) {
                std::ifstream f(d + "/applications/" + app + ".desktop");
                std::string   line;
                bool          found = false;
                while (!found && std::getline(f, line))
                    if (line.starts_with("Icon=")) {
                        icon  = line.substr(5);
                        found = true;
                    }
                own = found;
                if (found)
                    break;
            }
        std::string file;
        if (icon.starts_with("/"))
            file = own && std::filesystem::is_regular_file(icon, ec) ? icon : "";
        else if (!icon.empty() && icon.find('/') == std::string::npos)
            for (const auto& p : {local + "/icons/Avela/Style/apps/scalable/", local + "/icons/Avela/apps/scalable/", local + "/icons/Avela/logo/256/", local + "/icons/Avela/preferences/scalable/", local + "/icons/hicolor/scalable/apps/",
                                  sys + "/icons/hicolor/scalable/apps/", sys + "/icons/hicolor/128x128/apps/", sys + "/icons/hicolor/64x64/apps/", sys + "/icons/hicolor/48x48/apps/",
                                  sys + "/icons/breeze/apps/48/", sys + "/pixmaps/"}) {
                for (const char* e : {".svg", ".png"})
                    if (file.empty() && std::filesystem::exists(p + icon + e, ec))
                        file = p + icon + e;
                if (!file.empty())
                    break;
            }
        return known[app] = file;
    }

    // when the file was painted last; the colour engine does it anew for another colour or style
    inline std::filesystem::file_time_type iconStamp(const std::string& app) {
        std::error_code ec;
        const auto      file = iconFile(app);
        return file.empty() ? std::filesystem::file_time_type{} : std::filesystem::last_write_time(file, ec);
    }

    inline SP<Render::ITexture> icon(const std::string& app, int px) {
        const auto file = iconFile(app);
        if (file.empty())
            return nullptr;
        Hyprgraphics::CImage img(file, {(double)px * 2, (double)px * 2});
        if (!img.success() || !img.cairoSurface())
            return nullptr;
        auto*      src = img.cairoSurface()->cairo();
        const auto sz  = img.cairoSurface()->size();
        if (sz.x < 1 || sz.y < 1)
            return nullptr;
        auto* s = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, px, px);
        auto* k = cairo_create(s);
        cairo_scale(k, px / sz.x, px / sz.y);
        cairo_set_source_surface(k, src, 0, 0);
        cairo_pattern_set_filter(cairo_get_source(k), CAIRO_FILTER_BEST);
        cairo_paint(k);
        cairo_destroy(k);
        cairo_surface_flush(s);
        auto t = g_pHyprRenderer->createTexture(s);
        cairo_surface_destroy(s);
        return t;
    }
}
