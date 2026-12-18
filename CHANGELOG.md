## Version 1.10.1
- Added NPC details for Hyjal Summit and Barrow Deeps in the instance window.
- Fixed NPC portraits, ordering and details for several dungeons.
- Consolidated the instance mob-list layouts into one List layout. The List layout supports hover previews and right-clicking to show abilities.
- Added an option to include NPCs with no catalogued, listed, or learned abilities, and improved filtering for NPCs with available abilities.
- Improved tooltip line font handling and minimap/localized interface text.

## Version 1.10.0
- Added an Instance window options page with a preview and dedicated appearance settings.
- Added three mob-list layouts: hover for abilities, a separate ability panel, and click-to-expand abilities. The original layout is now called Single NPC selector. List and hover tooltip is the default.
- Added options to show NPC portraits and difficulty-coloured levels in mob lists, with boss and elite indicators where available.
- Added instance-only options to show NPC names and the "Known abilities" heading, and to display abilities without a tooltip frame.
- Made the instance window resizable to a narrower width and improved mob-list colours and spacing.
- The instance window now remembers its open state and selected dungeon or raid after reloading the UI.
- Added Onyxia to the Onyxia's Lair roster using existing ability data.
- Corrected Baroness Anastari's abilities to exclude spells cast by mind-controlled players.
- Changed "Hide" checkboxes to "Show" checkboxes while preserving existing settings.
- Updated German translations and clarified the minimap button tooltip.

## Version 1.9.1
- Added a Hide minimap button checkbox to the options panel.
- Added the option to hide ability icons in NPC tooltips.
- Added the `/fna options` command.

## Version 1.9.0
- Added a standalone "Instance Abilities" browser with a compact NPC roster and abilities for every Dungeon and Raid.
- Added a minimap button: left-click opens the Instance Abilities window, right-click opens the options.
- Excluded "Get Gossip, Test" from NPCs.

## Version 1.8.0
- Rebuilt the NPC ability database using Wowhead Forever NPC pages, with spell details from Wago.Tools. Some previously listed abilities may have changed.
- Added optional cooldown and resource cost details where available. These client-data values may differ from actual NPC behavior.
- Added options to sort tooltip abilities by their default order, name, or spell ID.
- Improved English and German descriptions.
- Added safeguards for restricted unit visibility values.
- Excluded Camp Benefits, Vigilant, and the seasonal abilities from tooltips.
- Separated localised spell data to make future translations easier to maintain.

## Version 1.7.0
- Added a tooltip preview in the options page.
- Support for German localisation thanks to [byi77](https://github.com/byi77).

## Version 1.6.0
- Added abilities for 143 new NPCs.
- Added missing abilities for 15 existing NPCs.
- Improved ability descriptions, icons, spell schools, and other details when the game client has limited information.
- Updated the options page layout and spacing with modern dropdowns, keybind-style capture button, and color picker.
- Fixed the options page sometimes appearing blank or showing white color swatches.
- Removed the "Never" ability detail display option. Existing settings are migrated by unchecking all ability details.

## Version 1.5.2
- Added abilities for NPCs in the Riverglades.

## Version 1.5.1
- Fixed an issue where ability icon borders would appear when hovering over objects.
- Removed the icon border checkbox and added "None" to the border-style dropdown. Selecting it hides ability icon borders.

## Version 1.5.0
- Added a dropdown to choose the texture used for colored ability icon borders.
- Added clickable previews for each ability icon border texture.
- Added a border style that automatically matches each ability's dispel type, with the regular aura frame as fallback.

## Version 1.4.2
- Added NPC ability data for additional Barrens, Tirisfal Glades, and Riverglades NPCs.
- Tweaked the default ability colors to match the modern UI dispel colors.
- Improved tooltip handling for restricted unit tokens in instanced content.

## Version 1.4.1
- Added support for showing abilities for neutral NPCs, with a separate option to enable or disable them.

## Version 1.4.0
- Added configurable category colours for poison, curse, disease, magic, and physical bleed ability names.
- Added a matching category-coloured border around each ability icon.
- Changed the default ability name colour to yellow and description colour to white.
- Added an optional dispel-type ability detail, separate from spell school.
- Set effect-type ability name colouring to off by default.

## Version 1.3.0
- Added an option to resize spell icons in NPC tooltips.
- Added a setting to show ability details inline or underneath the ability name.
- Added the project icon to the in-game addons page.

## Version 1.2.0
- Added a Hide the "Known abilities" line checkbox to the addon options.

## Version 1.1.0
- Added configurable colors for ability names, descriptions, and details, with a button to restore the original colors.
- Added descriptive tooltips with white setting-name headers throughout the options panel.
- Changed range, cast time, and spell school details to be disabled by default on a fresh install.
- Improved the options layout by aligning the detail checkboxes and color controls.

## Version 1.0.1
- Capitalised modifier keybinds and added more options for ability details.

## Version 1.0.0
- Initial release.