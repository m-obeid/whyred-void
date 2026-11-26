# Flatpak mounts the libhybris GL extension in place of Mesa
export FLATPAK_GL_DRIVERS=hybris
# Flatpak only applies the overrides of an app's own installation, so per-user apps need the GPU override too
if [ "$(id -u)" != 0 ] && [ -n "$HOME" ] && [ ! -e "$HOME/.local/share/flatpak/overrides/global" ]; then
	mkdir -p "$HOME/.local/share/flatpak/overrides" &&
		ln -s /var/lib/flatpak/overrides/global "$HOME/.local/share/flatpak/overrides/global"
fi
