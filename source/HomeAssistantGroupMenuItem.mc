//-----------------------------------------------------------------------------------
//
// Distributed under MIT Licence
//   See https://github.com/house-of-abbey/GarminHomeAssistant/blob/main/LICENSE
//
//-----------------------------------------------------------------------------------
//
// GarminHomeAssistant is a Garmin IQ application written in Monkey C and routinely
// tested on a Venu 2 device. The source code is provided at:
//            https://github.com/house-of-abbey/GarminHomeAssistant
//
// P A Abbey & J D Abbey & Someone0nEarth, 31 October 2023
//
//-----------------------------------------------------------------------------------

using Toybox.Lang;
using Toybox.Graphics;
using Toybox.WatchUi;

//! Menu button with an icon that opens a sub-menu, i.e. group, and optionally renders
//! a Home Assistant Template.
//
class HomeAssistantGroupMenuItem extends HomeAssistantMenuItem {
    private var mMenu as HomeAssistantView;
    private var mStatusIcon as GroupStatusIcon?;

    //! Class Constructor
    //
    function initialize(
        definition as Lang.Dictionary,
        template   as Lang.String,
        icon       as WatchUi.Drawable,
        options    as {
            :alignment as WatchUi.MenuItem.Alignment
        }?
    ) {
        if (options != null) {
            options[:icon] = icon;
        } else {
            options = { :icon => icon };
        }

        HomeAssistantMenuItem.initialize(
            definition.get("name") as Lang.String,
            template,
            options
        );

        mMenu = new HomeAssistantView(definition, null);
        if (template != null && self has :setIcon && mMenu has :setIcon) {
            mStatusIcon = new GroupStatusIcon();
            setIcon(mStatusIcon);
            mMenu.useGroupStatusIcon(mStatusIcon);
        }
    }

    function updateState(data as Lang.String or Lang.Dictionary or Lang.Number or Lang.Float or Null) as Void {
        HomeAssistantMenuItem.updateState(data);
        if (mStatusIcon != null) {
            var value = "?";
            if (data instanceof Lang.String) {
                value = data;
            } else if (data instanceof Lang.Number || data instanceof Lang.Float) {
                value = data.toString();
            }
            mStatusIcon.setValue(value);
            setIcon(mStatusIcon);
            mMenu.setIcon(mStatusIcon);
            WatchUi.requestUpdate();
        }
    }

    //! Return the submenu for this group menu item.
    //
    function getMenuView() as HomeAssistantView {
        return mMenu;
    }

}

 // Compact status drawable for the Instinct subscreen.
class GroupStatusIcon extends WatchUi.Drawable {
    private var mValue as Lang.String = "?";

    function initialize() {
        Drawable.initialize({:width => 32, :height => 32});
    }

    function setValue(value as Lang.String) as Void {
        mValue = value;
    }

    function draw(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(locX + 16, locY + 16, Graphics.FONT_XTINY, mValue,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
