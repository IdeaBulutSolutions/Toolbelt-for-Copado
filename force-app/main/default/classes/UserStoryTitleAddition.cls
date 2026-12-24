/**
 * Adds the value of a configurable User Story field (by default the Jira key) to the start or the end of the
 * user story title, for example "[PROJ-1234] Add new object" or "Add new object [PROJ-1234]".
 * The format sets how the value is written: Brackets "[PROJ-1234]", Colon "PROJ-1234:" or Dash "PROJ-1234 -".
 * At the end of the title the separator comes first: "Add new object: PROJ-1234", "Add new object - PROJ-1234".
 *
 * Configured by the Default record of Toolbelt_Setting__mdt. The source field is read by its API name, so the
 * package does not depend on the package that owns the field (for example copadoccmint).
 */
public with sharing class UserStoryTitleAddition {

    private static final String MODE_SUFFIX = 'Suffix';
    @TestVisible
    private static final String FORMAT_BRACKETS = 'Brackets';
    @TestVisible
    private static final String FORMAT_COLON = 'Colon';
    @TestVisible
    private static final String FORMAT_DASH = 'Dash';
    private static final List<String> FORMATS = new List<String>{ FORMAT_BRACKETS, FORMAT_COLON, FORMAT_DASH };
    private static final Integer MAX_TITLE_LENGTH =
        Schema.SObjectType.copado__User_Story__c.fields.copado__User_Story_Title__c.getLength();

    @TestVisible
    private static String settingName = 'Default';

    /** Lets tests run without depending on the values of the org's Default record. */
    @TestVisible
    private static Settings settingsOverride;

    public static void apply(List<copado__User_Story__c> stories, Map<Id, copado__User_Story__c> oldStories) {
        Settings settings = settingsOverride != null ? settingsOverride : loadSettings(settingName);
        if (settings == null || !settings.enabled || !isUserStoryField(settings.fieldName)) {
            return;
        }

        for (copado__User_Story__c story : stories) {
            copado__User_Story__c oldStory = oldStories == null ? null : oldStories.get(story.Id);
            String oldValue = oldStory == null ? null : asValue(oldStory.get(settings.fieldName));
            String newValue = asValue(story.get(settings.fieldName));

            String title = buildTitle(
                story.copado__User_Story_Title__c, oldValue, newValue, settings.isSuffix, settings.format,
                settings.allowTruncation
            );
            if (title != null && !title.equals(story.copado__User_Story_Title__c)) {
                story.copado__User_Story_Title__c = title;
            }
        }
    }

    /**
     * Returns the title with the tag for newValue at the configured end, in the configured format.
     * Tags for oldValue and newValue are first removed from both ends in every format, so a changed key, a removed
     * key, a Prefix/Suffix mode change and a format change are all handled, and saving the same record again does
     * not add the tag twice.
     * Returns the title unchanged when it is blank. When the new tag would not fit and truncation is off, returns
     * the title without any tag: the user's text is never cut, and a tag for an old key is not left behind.
     */
    @TestVisible
    private static String buildTitle(
        String title, String oldValue, String newValue, Boolean isSuffix, String format, Boolean allowTruncation
    ) {
        if (String.isBlank(title)) {
            return title;
        }

        String base = removeTag(removeTag(title, oldValue), newValue);
        if (String.isBlank(base)) {
            // The title is only a tag; leave it rather than saving an empty title.
            return title;
        }
        if (String.isBlank(newValue)) {
            return base;
        }

        String addition = isSuffix ? suffixFor(newValue, format) : prefixFor(newValue, format);
        Integer available = MAX_TITLE_LENGTH - addition.length();
        if (base.length() > available) {
            if (!allowTruncation || available <= 0) {
                // The new tag does not fit. Keep the user's text as it is, but drop a stale tag for an
                // old key so the title never shows the wrong key.
                return base;
            }
            base = base.left(available).trim();
        }
        return isSuffix ? base + addition : addition + base;
    }

    /**
     * Removes the tag for value, in any format, from the start and the end of title. Returns title unchanged if no
     * tag is found, and an empty string if title is only a tag.
     */
    private static String removeTag(String title, String value) {
        if (String.isBlank(value)) {
            return title;
        }
        String result = title.trim();
        for (String format : FORMATS) {
            if (result.equals(prefixFor(value, format).trim())) {
                return '';
            }
        }

        Boolean found = false;
        for (String format : FORMATS) {
            String prefix = prefixFor(value, format);
            if (result.startsWith(prefix)) {
                result = result.substring(prefix.length()).trim();
                found = true;
                break;
            }
        }
        for (String format : FORMATS) {
            String suffix = suffixFor(value, format);
            if (result.endsWith(suffix)) {
                result = result.substring(0, result.length() - suffix.length()).trim();
                found = true;
                break;
            }
        }
        return found ? result : title;
    }

    /** The text put before the title, separator included: "[PROJ-1234] ", "PROJ-1234: " or "PROJ-1234 - ". */
    private static String prefixFor(String value, String format) {
        String key = value.trim();
        if (format == FORMAT_COLON) {
            return key + ': ';
        }
        if (format == FORMAT_DASH) {
            return key + ' - ';
        }
        return '[' + key + '] ';
    }

    /** The text put after the title, separator included: " [PROJ-1234]", ": PROJ-1234" or " - PROJ-1234". */
    private static String suffixFor(String value, String format) {
        String key = value.trim();
        if (format == FORMAT_COLON) {
            return ': ' + key;
        }
        if (format == FORMAT_DASH) {
            return ' - ' + key;
        }
        return ' [' + key + ']';
    }

    private static String asValue(Object fieldValue) {
        String value = fieldValue == null ? null : String.valueOf(fieldValue).trim();
        return String.isBlank(value) ? null : value;
    }

    private static Boolean isUserStoryField(String fieldName) {
        if (String.isBlank(fieldName)) {
            return false;
        }
        Map<String, Schema.SObjectField> fields = Schema.SObjectType.copado__User_Story__c.fields.getMap();
        Schema.SObjectField field = fields.get(fieldName.trim().toLowerCase());
        return field != null && field != copado__User_Story__c.copado__User_Story_Title__c;
    }

    @TestVisible
    private static Settings loadSettings(String name) {
        Toolbelt_Setting__mdt record = Toolbelt_Setting__mdt.getInstance(name);
        if (record == null) {
            return null;
        }
        return new Settings(
            record.User_Story_Title_Addition_Enabled__c,
            record.User_Story_Title_Addition_Field__c,
            record.User_Story_Title_Addition_Mode__c,
            record.User_Story_Title_Addition_Format__c,
            record.User_Story_Title_Allow_Truncation__c
        );
    }

    @TestVisible
    private class Settings {
        public Boolean enabled;
        public String fieldName;
        public Boolean isSuffix;
        public String format;
        public Boolean allowTruncation;

        public Settings(Boolean enabled, String fieldName, String mode, String format, Boolean allowTruncation) {
            this.enabled = enabled == true;
            this.fieldName = fieldName == null ? null : fieldName.trim();
            this.isSuffix = MODE_SUFFIX.equalsIgnoreCase(mode);
            this.format = toFormat(format);
            this.allowTruncation = allowTruncation == true;
        }

        /** Matches the format case-insensitively; a blank or unknown value means Brackets, the original format. */
        private String toFormat(String value) {
            for (String known : FORMATS) {
                if (known.equalsIgnoreCase(value == null ? null : value.trim())) {
                    return known;
                }
            }
            return FORMAT_BRACKETS;
        }
    }
}
