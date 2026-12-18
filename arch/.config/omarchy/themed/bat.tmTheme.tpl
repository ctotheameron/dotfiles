<?xml version="1.0" encoding="UTF-8"?>
<!--
  Omarchy template: bat / delta syntax highlighting theme.

  Rendered on every `omarchy theme set` into
  ~/.local/state/omarchy/current/theme/bat.tmTheme, then installed into
  ~/.config/bat/themes/omarchy.tmTheme by the theme-set hook, which also runs
  `bat cache --build` (bat only reads themes from its cache).

  Selected on Arch via BAT_THEME=omarchy in ~/.config/zsh/omarchy.zsh, which is
  stowed only on Arch — macOS never sets it, so bat falls back to the
  "Catppuccin Mocha" theme named in ~/.config/bat/config.

  Full truecolor rather than the 16-colour `ansi` theme, so syntax
  highlighting keeps its fidelity while still following the current theme.
-->
<plist version="1.0">
<dict>
	<key>name</key>
	<string>omarchy</string>
	<key>semanticClass</key>
	<string>{{ theme_type }}.omarchy</string>
	<key>uuid</key>
	<string>c7f9b3a4-1d2e-4f5a-8b6c-0e1d2f3a4b5c</string>
	<key>colorSpaceName</key>
	<string>sRGB</string>
	<key>settings</key>
	<array>
		<dict>
			<key>settings</key>
			<dict>
				<key>background</key>
				<string>{{ background }}</string>
				<key>foreground</key>
				<string>{{ foreground }}</string>
				<key>caret</key>
				<string>{{ bright_foreground }}</string>
				<key>lineHighlight</key>
				<string>{{ lighter_background }}</string>
				<key>selection</key>
				<string>{{ selection }}</string>
				<key>invisibles</key>
				<string>{{ muted }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>Comment</string>
			<key>scope</key>
			<string>comment, punctuation.definition.comment</string>
			<key>settings</key>
			<dict>
				<key>fontStyle</key>
				<string>italic</string>
				<key>foreground</key>
				<string>{{ muted }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>String</string>
			<key>scope</key>
			<string>string, string.quoted, meta.string</string>
			<key>settings</key>
			<dict>
				<key>foreground</key>
				<string>{{ green }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>Number, Constant</string>
			<key>scope</key>
			<string>constant.numeric, constant.language, constant.character, constant.other</string>
			<key>settings</key>
			<dict>
				<key>foreground</key>
				<string>{{ orange }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>Keyword, Storage</string>
			<key>scope</key>
			<string>keyword, storage.type, storage.modifier, keyword.control</string>
			<key>settings</key>
			<dict>
				<key>foreground</key>
				<string>{{ magenta }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>Operator</string>
			<key>scope</key>
			<string>keyword.operator, punctuation.separator, punctuation.terminator</string>
			<key>settings</key>
			<dict>
				<key>foreground</key>
				<string>{{ cyan }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>Function</string>
			<key>scope</key>
			<string>entity.name.function, support.function, meta.function-call</string>
			<key>settings</key>
			<dict>
				<key>foreground</key>
				<string>{{ blue }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>Type, Class</string>
			<key>scope</key>
			<string>entity.name.type, entity.name.class, support.type, support.class, entity.other.inherited-class</string>
			<key>settings</key>
			<dict>
				<key>foreground</key>
				<string>{{ yellow }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>Variable, Parameter</string>
			<key>scope</key>
			<string>variable, variable.parameter, variable.other</string>
			<key>settings</key>
			<dict>
				<key>foreground</key>
				<string>{{ foreground }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>Tag, Selector</string>
			<key>scope</key>
			<string>entity.name.tag, entity.other.attribute-name, meta.selector</string>
			<key>settings</key>
			<dict>
				<key>foreground</key>
				<string>{{ red }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>Invalid</string>
			<key>scope</key>
			<string>invalid, invalid.illegal</string>
			<key>settings</key>
			<dict>
				<key>foreground</key>
				<string>{{ bright_red }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>Markup heading</string>
			<key>scope</key>
			<string>markup.heading, entity.name.section</string>
			<key>settings</key>
			<dict>
				<key>fontStyle</key>
				<string>bold</string>
				<key>foreground</key>
				<string>{{ blue }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>Markup inserted / deleted</string>
			<key>scope</key>
			<string>markup.inserted</string>
			<key>settings</key>
			<dict>
				<key>foreground</key>
				<string>{{ green }}</string>
			</dict>
		</dict>
		<dict>
			<key>name</key>
			<string>Markup deleted</string>
			<key>scope</key>
			<string>markup.deleted</string>
			<key>settings</key>
			<dict>
				<key>foreground</key>
				<string>{{ red }}</string>
			</dict>
		</dict>
	</array>
</dict>
</plist>
