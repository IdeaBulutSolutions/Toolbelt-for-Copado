@IsTest
private class UserStoryTitleAdditionTest {

    // A Copado text field that exists in every org with Copado, so the tests do not depend on copadoccmint
    // or on the values of the org's Default record.
    private static final String ADDITION_FIELD = 'copado__Base_Branch__c';
    private static final String TITLE = 'Add new object';
    private static final String KEY = 'PROJ-1234';

    private static final String BRACKETS = UserStoryTitleAddition.FORMAT_BRACKETS;
    private static final String COLON = UserStoryTitleAddition.FORMAT_COLON;
    private static final String DASH = UserStoryTitleAddition.FORMAT_DASH;

    private static void configure(Boolean enabled, String fieldName, String mode, Boolean allowTruncation) {
        configure(enabled, fieldName, mode, null, allowTruncation);
    }

    private static void configure(
        Boolean enabled, String fieldName, String mode, String format, Boolean allowTruncation
    ) {
        UserStoryTitleAddition.settingsOverride =
            new UserStoryTitleAddition.Settings(enabled, fieldName, mode, format, allowTruncation);
    }

    private static String build(String title, String oldValue, String newValue, Boolean isSuffix) {
        return build(title, oldValue, newValue, isSuffix, BRACKETS);
    }

    private static String build(String title, String oldValue, String newValue, Boolean isSuffix, String format) {
        return UserStoryTitleAddition.buildTitle(title, oldValue, newValue, isSuffix, format, false);
    }

    // buildTitle

    @IsTest
    static void addsPrefix() {
        Assert.areEqual('[PROJ-1234] Add new object', build(TITLE, null, KEY, false));
    }

    @IsTest
    static void addsSuffix() {
        Assert.areEqual('Add new object [PROJ-1234]', build(TITLE, null, KEY, true));
    }

    @IsTest
    static void doesNotAddTagTwice() {
        Assert.areEqual('[PROJ-1234] Add new object', build('[PROJ-1234] Add new object', KEY, KEY, false));
        Assert.areEqual('Add new object [PROJ-1234]', build('Add new object [PROJ-1234]', KEY, KEY, true));
    }

    @IsTest
    static void replacesTagWhenKeyChanges() {
        Assert.areEqual(
            '[PROJ-5678] Add new object', build('[PROJ-1234] Add new object', KEY, 'PROJ-5678', false)
        );
        Assert.areEqual(
            'Add new object [PROJ-5678]', build('Add new object [PROJ-1234]', KEY, 'PROJ-5678', true)
        );
    }

    @IsTest
    static void removesTagWhenKeyIsCleared() {
        Assert.areEqual(TITLE, build('[PROJ-1234] Add new object', KEY, null, false));
        Assert.areEqual(TITLE, build('Add new object [PROJ-1234]', KEY, null, true));
    }

    @IsTest
    static void leavesTitleUntouchedWhenThereIsNoTagToRemove() {
        Assert.areEqual(' Add new object ', build(' Add new object ', null, null, false));
    }

    @IsTest
    static void movesTagWhenModeChanges() {
        Assert.areEqual('Add new object [PROJ-1234]', build('[PROJ-1234] Add new object', KEY, KEY, true));
        Assert.areEqual('[PROJ-1234] Add new object', build('Add new object [PROJ-1234]', KEY, KEY, false));
    }

    @IsTest
    static void leavesBlankOrTagOnlyTitleUnchanged() {
        Assert.isNull(build(null, null, KEY, false));
        Assert.areEqual('', build('', null, KEY, false));
        Assert.areEqual('[PROJ-1234]', build('[PROJ-1234]', KEY, KEY, false));
    }

    @IsTest
    static void truncatesEndOfTitleWhenAllowed() {
        String longTitle = 'a'.repeat(250);

        String result = UserStoryTitleAddition.buildTitle(longTitle, null, KEY, false, BRACKETS, true);

        Assert.areEqual(255, result.length());
        Assert.isTrue(result.startsWith('[PROJ-1234] aaa'), result);

        result = UserStoryTitleAddition.buildTitle(longTitle, null, KEY, true, BRACKETS, true);

        Assert.areEqual(255, result.length());
        Assert.isTrue(result.endsWith('aaa [PROJ-1234]'), result);
    }

    @IsTest
    static void leavesLongTitleUnchangedWhenTruncationIsOff() {
        String longTitle = 'a'.repeat(250);

        Assert.areEqual(longTitle, UserStoryTitleAddition.buildTitle(longTitle, null, KEY, false, BRACKETS, false));
    }

    @IsTest
    static void removesStaleTagWhenLongerNewTagDoesNotFitAndTruncationIsOff() {
        // 10 + 1 + 244 = 255 fits; the new tag is one character longer, so it does not.
        String text = 'a'.repeat(244);

        Assert.areEqual(
            text, UserStoryTitleAddition.buildTitle(
                '[PROJ-999] ' + text, 'PROJ-999', 'PROJ-1000', false, BRACKETS, false
            )
        );
        Assert.areEqual(
            text, UserStoryTitleAddition.buildTitle(
                text + ' [PROJ-999]', 'PROJ-999', 'PROJ-1000', true, BRACKETS, false
            )
        );
    }

    // Formats

    @IsTest
    static void addsEachFormatAsPrefix() {
        Assert.areEqual('[PROJ-1234] Add new object', build(TITLE, null, KEY, false, BRACKETS));
        Assert.areEqual('PROJ-1234: Add new object', build(TITLE, null, KEY, false, COLON));
        Assert.areEqual('PROJ-1234 - Add new object', build(TITLE, null, KEY, false, DASH));
    }

    @IsTest
    static void addsEachFormatAsSuffixWithTheSeparatorFirst() {
        Assert.areEqual('Add new object [PROJ-1234]', build(TITLE, null, KEY, true, BRACKETS));
        Assert.areEqual('Add new object: PROJ-1234', build(TITLE, null, KEY, true, COLON));
        Assert.areEqual('Add new object - PROJ-1234', build(TITLE, null, KEY, true, DASH));
    }

    @IsTest
    static void doesNotAddColonOrDashTagTwice() {
        Assert.areEqual('PROJ-1234: Add new object', build('PROJ-1234: Add new object', KEY, KEY, false, COLON));
        Assert.areEqual('PROJ-1234 - Add new object', build('PROJ-1234 - Add new object', KEY, KEY, false, DASH));
        Assert.areEqual('Add new object: PROJ-1234', build('Add new object: PROJ-1234', KEY, KEY, true, COLON));
        Assert.areEqual('Add new object - PROJ-1234', build('Add new object - PROJ-1234', KEY, KEY, true, DASH));
    }

    @IsTest
    static void replacesTagWhenFormatChanges() {
        Assert.areEqual('PROJ-1234: Add new object', build('[PROJ-1234] Add new object', KEY, KEY, false, COLON));
        Assert.areEqual('PROJ-1234 - Add new object', build('PROJ-1234: Add new object', KEY, KEY, false, DASH));
        Assert.areEqual('[PROJ-1234] Add new object', build('PROJ-1234 - Add new object', KEY, KEY, false, BRACKETS));
        Assert.areEqual('Add new object: PROJ-1234', build('Add new object [PROJ-1234]', KEY, KEY, true, COLON));
    }

    @IsTest
    static void replacesTagWhenFormatAndModeChange() {
        Assert.areEqual('Add new object - PROJ-1234', build('PROJ-1234: Add new object', KEY, KEY, true, DASH));
        Assert.areEqual('[PROJ-1234] Add new object', build('Add new object - PROJ-1234', KEY, KEY, false, BRACKETS));
    }

    @IsTest
    static void replacesKeyInColonAndDashFormats() {
        Assert.areEqual(
            'PROJ-5678: Add new object', build('PROJ-1234: Add new object', KEY, 'PROJ-5678', false, COLON)
        );
        Assert.areEqual(
            'Add new object - PROJ-5678', build('Add new object - PROJ-1234', KEY, 'PROJ-5678', true, DASH)
        );
    }

    @IsTest
    static void removesColonAndDashTagsWhenKeyIsCleared() {
        Assert.areEqual(TITLE, build('PROJ-1234: Add new object', KEY, null, false, COLON));
        Assert.areEqual(TITLE, build('PROJ-1234 - Add new object', KEY, null, false, DASH));
        Assert.areEqual(TITLE, build('Add new object: PROJ-1234', KEY, null, true, COLON));
        Assert.areEqual(TITLE, build('Add new object - PROJ-1234', KEY, null, true, DASH));
    }

    @IsTest
    static void leavesTitleWithoutTheKeyUntouched() {
        // A colon or dash that belongs to the user's own text is not taken for a tag.
        Assert.areEqual('PROJ-1234: Fix: login page', build('Fix: login page', null, KEY, false, COLON));
        Assert.areEqual('Release - part 2', build('Release - part 2', KEY, null, true, DASH));
    }

    @IsTest
    static void leavesTagOnlyTitleUnchangedInEveryFormat() {
        Assert.areEqual('PROJ-1234:', build('PROJ-1234:', KEY, KEY, false, COLON));
        Assert.areEqual('PROJ-1234 -', build('PROJ-1234 -', KEY, KEY, false, DASH));
    }

    @IsTest
    static void truncatesWithColonAndDashFormats() {
        String longTitle = 'a'.repeat(250);

        String result = UserStoryTitleAddition.buildTitle(longTitle, null, KEY, false, COLON, true);
        Assert.areEqual(255, result.length());
        Assert.isTrue(result.startsWith('PROJ-1234: aaa'), result);

        result = UserStoryTitleAddition.buildTitle(longTitle, null, KEY, true, DASH, true);
        Assert.areEqual(255, result.length());
        Assert.isTrue(result.endsWith('aaa - PROJ-1234'), result);
    }

    @IsTest
    static void treatsBlankOrUnknownFormatAsBracketsAndIgnoresCase() {
        Assert.areEqual(BRACKETS, new UserStoryTitleAddition.Settings(true, ADDITION_FIELD, 'Prefix', null, false).format);
        Assert.areEqual(BRACKETS, new UserStoryTitleAddition.Settings(true, ADDITION_FIELD, 'Prefix', ' ', false).format);
        Assert.areEqual(BRACKETS, new UserStoryTitleAddition.Settings(true, ADDITION_FIELD, 'Prefix', 'Pipe', false).format);
        Assert.areEqual(COLON, new UserStoryTitleAddition.Settings(true, ADDITION_FIELD, 'Prefix', ' colon ', false).format);
        Assert.areEqual(DASH, new UserStoryTitleAddition.Settings(true, ADDITION_FIELD, 'Prefix', 'DASH', false).format);
    }

    // apply

    @IsTest
    static void appliesOnInsertAndUpdate() {
        configure(true, ADDITION_FIELD, 'Prefix', false);
        Id storyId = fakeStoryId();
        copado__User_Story__c story = new copado__User_Story__c(
            Id = storyId, copado__User_Story_Title__c = TITLE, copado__Base_Branch__c = KEY
        );

        UserStoryTitleAddition.apply(new List<copado__User_Story__c>{ story }, null);

        Assert.areEqual('[PROJ-1234] Add new object', story.copado__User_Story_Title__c);

        copado__User_Story__c oldStory = story.clone(true);
        story.copado__Base_Branch__c = 'PROJ-5678';

        UserStoryTitleAddition.apply(
            new List<copado__User_Story__c>{ story }, new Map<Id, copado__User_Story__c>{ storyId => oldStory }
        );

        Assert.areEqual('[PROJ-5678] Add new object', story.copado__User_Story_Title__c);
    }

    @IsTest
    static void usesSuffixMode() {
        configure(true, ADDITION_FIELD, 'suffix', false);
        copado__User_Story__c story = newStory();

        UserStoryTitleAddition.apply(new List<copado__User_Story__c>{ story }, null);

        Assert.areEqual('Add new object [PROJ-1234]', story.copado__User_Story_Title__c);
    }

    @IsTest
    static void usesConfiguredFormat() {
        configure(true, ADDITION_FIELD, 'Suffix', 'Dash', false);
        copado__User_Story__c story = newStory();

        UserStoryTitleAddition.apply(new List<copado__User_Story__c>{ story }, null);

        Assert.areEqual('Add new object - PROJ-1234', story.copado__User_Story_Title__c);
    }

    @IsTest
    static void doesNothingWhenDisabled() {
        configure(false, ADDITION_FIELD, 'Prefix', false);
        copado__User_Story__c story = newStory();

        UserStoryTitleAddition.apply(new List<copado__User_Story__c>{ story }, null);

        Assert.areEqual(TITLE, story.copado__User_Story_Title__c);
    }

    @IsTest
    static void doesNothingWhenFieldDoesNotExist() {
        configure(true, 'Field_That_Does_Not_Exist__c', 'Prefix', false);
        copado__User_Story__c story = newStory();

        UserStoryTitleAddition.apply(new List<copado__User_Story__c>{ story }, null);

        Assert.areEqual(TITLE, story.copado__User_Story_Title__c);
    }

    @IsTest
    static void doesNothingWhenFieldIsTheTitle() {
        configure(true, 'copado__User_Story_Title__c', 'Prefix', false);
        copado__User_Story__c story = newStory();

        UserStoryTitleAddition.apply(new List<copado__User_Story__c>{ story }, null);

        Assert.areEqual(TITLE, story.copado__User_Story_Title__c);
    }

    @IsTest
    static void doesNothingWhenSettingRecordIsMissing() {
        UserStoryTitleAddition.settingName = 'Record_That_Does_Not_Exist';
        copado__User_Story__c story = newStory();

        UserStoryTitleAddition.apply(new List<copado__User_Story__c>{ story }, null);

        Assert.isNull(UserStoryTitleAddition.loadSettings('Record_That_Does_Not_Exist'));
        Assert.areEqual(TITLE, story.copado__User_Story_Title__c);
    }

    @IsTest
    static void loadsDefaultRecord() {
        UserStoryTitleAddition.Settings settings = UserStoryTitleAddition.loadSettings('Default');

        Assert.isNotNull(settings, 'The package ships a Toolbelt_Setting__mdt record named Default');
    }

    // Trigger

    @IsTest
    static void triggerAddsTagOnInsertAndReplacesItOnUpdate() {
        configure(true, ADDITION_FIELD, 'Prefix', false);
        copado__User_Story__c story = newStory();

        Test.startTest();
        insert story;
        story.copado__Base_Branch__c = 'PROJ-5678';
        update story;
        Test.stopTest();

        story = [SELECT copado__User_Story_Title__c FROM copado__User_Story__c WHERE Id = :story.Id];
        Assert.areEqual('[PROJ-5678] Add new object', story.copado__User_Story_Title__c);
    }

    @IsTest
    static void triggerAppliesFormatToTwoHundredStories() {
        configure(true, ADDITION_FIELD, 'Prefix', 'Colon', false);
        List<copado__User_Story__c> stories = new List<copado__User_Story__c>();
        for (Integer i = 0; i < 200; i++) {
            stories.add(new copado__User_Story__c(
                copado__User_Story_Title__c = TITLE + ' ' + i, copado__Base_Branch__c = 'PROJ-' + i
            ));
        }
        stories.add(new copado__User_Story__c(copado__User_Story_Title__c = TITLE));

        Test.startTest();
        insert stories;
        Test.stopTest();

        Map<Id, copado__User_Story__c> saved = new Map<Id, copado__User_Story__c>(
            [SELECT copado__User_Story_Title__c FROM copado__User_Story__c WHERE Id IN :stories]
        );
        for (Integer i = 0; i < 200; i++) {
            Assert.areEqual(
                'PROJ-' + i + ': ' + TITLE + ' ' + i, saved.get(stories[i].Id).copado__User_Story_Title__c
            );
        }
        Assert.areEqual(TITLE, saved.get(stories[200].Id).copado__User_Story_Title__c, 'Blank key: title unchanged');
    }

    private static copado__User_Story__c newStory() {
        return new copado__User_Story__c(copado__User_Story_Title__c = TITLE, copado__Base_Branch__c = KEY);
    }

    private static Id fakeStoryId() {
        return copado__User_Story__c.SObjectType.getDescribe().getKeyPrefix() + '000000000001';
    }
}
