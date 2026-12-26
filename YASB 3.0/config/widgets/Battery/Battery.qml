import Yasb.Widgets

// YASB's Battery with its settings; change any value here
Battery {
    settings {
        // Placeholders: {percent} {time_remaining} {is_charging} {power} {voltage} {capacity} {full_capacity}
        // {designed_capacity} {temperature} {cycle_count} {health} {chemistry}; "" shows only the icons.
        // Right-click shows the alternate label.
        label: "{percent}%"
        alternateLabel: "{percent}% | remaining: {time_remaining}"
        updateInterval: 5000
        // {time_remaining} in words ("2 hours") instead of H:MM:SS
        timeRemainingNatural: false
        timeRemainingUnlimited: "unlimited"
        // Hide the widget on systems without a battery, otherwise it says so
        hideUnsupported: true
        // Highest percentage of each status, above high is full
        criticalThreshold: 25
        lowThreshold: 35
        mediumThreshold: 75
        highThreshold: 95
        // Glyphs from empty to full; the percentage picks one, spread over however many there are
        batteryIcons: ["\ue850", "\ue851", "\ue852", "\ue853", "\ue854", "\ue855", "\ue856", "\ue857", "\ue858", "\ue859", "\ue83f"]
        chargingIcons: ["\ue85a", "\ue85b", "\ue85c", "\ue85d", "\ue85e", "\ue85f", "\ue860", "\ue861", "\ue862", "\ue83e", "\uea93"]
        // The charging icon blinks while the battery charges
        blinkCharging: true
        blinkInterval: 500
        // Text on the bar takes the theme's colour, and labels the bar's font; parts set in font replace the bar's
        textColor: theme.colors.text
        // The icon takes the theme's icon font, each part unless the widget file sets it
        iconSize: theme.bar.iconFont.pixelSize
        iconFont.family: "Segoe Fluent Icons"
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // The icon by status, and while it blinks
        criticalColor: "#d92d20"
        lowColor: "#f97316"
        mediumColor: settings.textColor
        highColor: settings.textColor
        fullColor: settings.textColor
        chargingColor: "#2563eb"
        blinkingColor: "#3b82f6"
        popupWidth: 400
        // Whether the apps' use also counts what they used while plugged in, until it is switched in the popup
        countPluggedIn: false
        // Scroll the apps when they exceed this height
        maxListHeight: 140
        // The charge indicator and history chart
        onBatteryColor: theme.colors.accent
        pluggedInColor: theme.colors.success
        errorColor: theme.colors.critical
        activeColor: theme.colors.accent
        // The popup: the theme's, unless set here
        popupColor: theme.popup.background
        popupBorderColor: theme.popup.border
        popupTextColor: theme.colors.text
        popupSecondaryTextColor: theme.colors.textSecondary
        popupTertiaryTextColor: theme.colors.textTertiary
        popupDividerColor: theme.colors.divider
        popupHoverColor: theme.colors.hover
        popupSelectedColor: theme.colors.selected
        popupRadius: theme.popup.radius
        popupGap: theme.popup.gap
        popupOpenDuration: theme.popup.openDuration
        popupCloseDuration: theme.popup.closeDuration
        // Text in the popup: the theme's font family, in this widget's sizes
        popupFont.family: theme.popup.font.family
        popupFont.pixelSize: 13
        popupSmallFont.family: theme.popup.font.family
        popupSmallFont.pixelSize: 12
        popupTitleFont.family: theme.popup.font.family
        popupTitleFont.pixelSize: 16
        popupTitleFont.weight: 600
        // The charge at the top, the power state next to it, and each reading's value
        percentFont.family: theme.popup.font.family
        percentFont.pixelSize: 28
        percentFont.weight: 500
        stateFont.family: theme.popup.font.family
        stateFont.pixelSize: 18
        stateFont.weight: 600
        readingFont.family: theme.popup.font.family
        readingFont.pixelSize: 14
        readingFont.weight: 600
        popupIcons {
            energySaver: "\uec0a"
        }
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        popupIconSize: 16
    }
}
