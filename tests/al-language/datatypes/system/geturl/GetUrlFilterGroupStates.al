// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Assert; own objects 68951-68953
// Facts: GetUrl(ClientType::Web, Company, ObjectType::Page, Id, Record, true) writes into filter= only the filters of the record's
//   current filter group (measured: current group 0, 2 and 4, other filters in groups 0, 2 and 4). It writes no filter= and no
//   bookmark= when that group has none. Corpus pull request 2973 measures further states with current groups 0 and 2.
//   Tracks al-runner issue 12285.
// BC versions: 27, 28, 29

// local object: a table with three filterable fields, so groups can filter the same or different fields
table 68951 "SYS GetUrlGroup Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No"; Integer) { }
        field(2; "Code Value"; Code[20]) { }
        field(3; Name; Text[50]) { }
    }
    keys { key(PK; "Entry No") { Clustered = true; } }
}

// local object: the page GetUrl points at
page 68952 "SYS GetUrlGroup Rows"
{
    PageType = List;
    SourceTable = "SYS GetUrlGroup Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Entry No"; Rec."Entry No") { ApplicationArea = All; }
            }
        }
    }
}

codeunit 68953 "SYS GetUrlGroup Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Row.DeleteAll();
    end;

    // the filter= part of the URL, empty when there is none
    local procedure FilterPart(var Row: Record "SYS GetUrlGroup Row"): Text
    var
        Url: Text;
        P: Integer;
    begin
        Url := GetUrl(ClientType::Web, 'My Company', ObjectType::Page, Page::"SYS GetUrlGroup Rows", Row, true);
        Assert.IsTrue(StrPos(Url, 'page=68952') > 0, 'the page is in the URL');
        Assert.AreEqual(0, StrPos(Url, 'bookmark='), 'no bookmark');
        P := StrPos(Url, '&filter=');
        if P = 0 then
            exit('');
        exit(CopyStr(Url, P));
    end;

    [Test]
    procedure GetUrl_CurrentGroup2_NoFilter_WritesNoFilter()
    // CLAIM: no filter at all in current group 2 gives no filter= part.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(2);
        Assert.AreEqual('', FilterPart(Row), 'filter part');
        Row.SetFilter("Entry No", '9');
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%279%27', FilterPart(Row), 'control: a filter in the same group shows');
    end;

    [Test]
    procedure GetUrl_CurrentGroup2_FilterInGroup0Only_NotShown()
    // CLAIM: a filter only in group 0 is not shown while the current group is 2.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(2);
        Assert.AreEqual('', FilterPart(Row), 'filter part');
        Row.FilterGroup(0);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%275%27', FilterPart(Row), 'control: the filter is set and shows in its group');
    end;

    [Test]
    procedure GetUrl_CurrentGroup2_TwoFiltersInGroup0Only_NotShown()
    // CLAIM: two filters only in group 0 are not shown while the current group is 2.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(0);
        Row.SetFilter("Code Value", 'A*');
        Row.FilterGroup(2);
        Assert.AreEqual('', FilterPart(Row), 'filter part');
        Row.FilterGroup(0);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%275%27%20AND%20%27Code%20Value%27%20IS%20%27A%2A%27', FilterPart(Row), 'control: the filter is set and shows in its group');
    end;

    [Test]
    procedure GetUrl_CurrentGroup2_FilterInGroup4Only_NotShown()
    // CLAIM: a filter only in group 4 is not shown while the current group is 2.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(4);
        Row.SetFilter("Entry No", '7');
        Row.FilterGroup(2);
        Assert.AreEqual('', FilterPart(Row), 'filter part');
        Row.FilterGroup(4);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%277%27', FilterPart(Row), 'control: the filter is set and shows in its group');
    end;

    [Test]
    procedure GetUrl_CurrentGroup2_Groups2And4DifferentFields_ShowsGroup2()
    // CLAIM: with filters in groups 2 and 4 on different fields, only the group 2 filter is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(2);
        Row.SetFilter("Entry No", '6');
        Row.FilterGroup(4);
        Row.SetFilter("Code Value", 'B*');
        Row.FilterGroup(2);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%276%27', FilterPart(Row), 'filter part');
    end;

    [Test]
    procedure GetUrl_CurrentGroup2_Groups2And4SameField_ShowsGroup2()
    // CLAIM: with filters in groups 2 and 4 on one field, the group 2 value is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(2);
        Row.SetFilter("Entry No", '6');
        Row.FilterGroup(4);
        Row.SetFilter("Entry No", '7');
        Row.FilterGroup(2);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%276%27', FilterPart(Row), 'filter part');
    end;

    [Test]
    procedure GetUrl_CurrentGroup2_Groups0And4DifferentFields_NotShown()
    // CLAIM: filters in groups 0 and 4 on different fields are not shown while the current group is 2.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(4);
        Row.SetFilter("Code Value", 'B*');
        Row.FilterGroup(2);
        Assert.AreEqual('', FilterPart(Row), 'filter part');
        Row.FilterGroup(0);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%275%27', FilterPart(Row), 'control: the filter is set and shows in its group');
    end;

    [Test]
    procedure GetUrl_CurrentGroup2_Groups0And4SameField_NotShown()
    // CLAIM: filters in groups 0 and 4 on one field are not shown while the current group is 2.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(4);
        Row.SetFilter("Entry No", '7');
        Row.FilterGroup(2);
        Assert.AreEqual('', FilterPart(Row), 'filter part');
        Row.FilterGroup(4);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%277%27', FilterPart(Row), 'control: the filter is set and shows in its group');
    end;

    [Test]
    procedure GetUrl_CurrentGroup2_Groups0And2And4DifferentFields_ShowsGroup2()
    // CLAIM: with filters in groups 0, 2 and 4 on three fields, only the group 2 filter is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(2);
        Row.SetFilter("Code Value", 'A*');
        Row.FilterGroup(4);
        Row.SetFilter(Name, 'x*');
        Row.FilterGroup(2);
        Assert.AreEqual('&filter=%27Code%20Value%27%20IS%20%27A%2A%27', FilterPart(Row), 'filter part');
    end;

    [Test]
    procedure GetUrl_CurrentGroup2_Groups0And2And4SameField_ShowsGroup2()
    // CLAIM: with filters in groups 0, 2 and 4 on one field, the group 2 value is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(2);
        Row.SetFilter("Entry No", '6');
        Row.FilterGroup(4);
        Row.SetFilter("Entry No", '7');
        Row.FilterGroup(2);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%276%27', FilterPart(Row), 'filter part');
    end;

    [Test]
    procedure GetUrl_CurrentGroup2_Groups0And2SameField_ShowsGroup2()
    // CLAIM: with different values for one field in groups 0 and 2, the group 2 value is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(2);
        Row.SetFilter("Entry No", '6');
        Row.FilterGroup(2);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%276%27', FilterPart(Row), 'filter part');
    end;

    [Test]
    procedure GetUrl_CurrentGroup2_Group0TwoFieldsAndGroup2_ShowsGroup2()
    // CLAIM: with two fields filtered in group 0 and one of them also in group 2, only the group 2 filter is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(0);
        Row.SetFilter("Code Value", 'A*');
        Row.FilterGroup(2);
        Row.SetFilter("Entry No", '6');
        Row.FilterGroup(2);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%276%27', FilterPart(Row), 'filter part');
    end;

    [Test]
    procedure GetUrl_CurrentGroup0_Groups0And4DifferentFields_ShowsGroup0()
    // CLAIM: with filters in groups 0 and 4 on different fields, only the group 0 filter is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(4);
        Row.SetFilter("Code Value", 'B*');
        Row.FilterGroup(0);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%275%27', FilterPart(Row), 'filter part');
    end;

    [Test]
    procedure GetUrl_CurrentGroup0_Groups0And4SameField_ShowsGroup0()
    // CLAIM: with filters in groups 0 and 4 on one field, the group 0 value is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(4);
        Row.SetFilter("Entry No", '7');
        Row.FilterGroup(0);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%275%27', FilterPart(Row), 'filter part');
    end;

    [Test]
    procedure GetUrl_CurrentGroup0_Groups2And4DifferentFields_NotShown()
    // CLAIM: filters in groups 2 and 4 on different fields are not shown while the current group is 0.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(2);
        Row.SetFilter("Code Value", 'A*');
        Row.FilterGroup(4);
        Row.SetFilter("Entry No", '7');
        Row.FilterGroup(0);
        Assert.AreEqual('', FilterPart(Row), 'filter part');
        Row.FilterGroup(2);
        Assert.AreEqual('&filter=%27Code%20Value%27%20IS%20%27A%2A%27', FilterPart(Row), 'control: the filter is set and shows in its group');
    end;

    [Test]
    procedure GetUrl_CurrentGroup0_Groups2And4SameField_NotShown()
    // CLAIM: filters in groups 2 and 4 on one field are not shown while the current group is 0.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(2);
        Row.SetFilter("Entry No", '6');
        Row.FilterGroup(4);
        Row.SetFilter("Entry No", '7');
        Row.FilterGroup(0);
        Assert.AreEqual('', FilterPart(Row), 'filter part');
        Row.FilterGroup(2);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%276%27', FilterPart(Row), 'control: the filter is set and shows in its group');
    end;

    [Test]
    procedure GetUrl_CurrentGroup0_Groups0And2And4DifferentFields_ShowsGroup0()
    // CLAIM: with filters in groups 0, 2 and 4 on three fields, only the group 0 filter is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(2);
        Row.SetFilter("Code Value", 'A*');
        Row.FilterGroup(4);
        Row.SetFilter(Name, 'x*');
        Row.FilterGroup(0);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%275%27', FilterPart(Row), 'filter part');
    end;

    [Test]
    procedure GetUrl_CurrentGroup0_Groups0And2And4SameField_ShowsGroup0()
    // CLAIM: with filters in groups 0, 2 and 4 on one field, the group 0 value is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(2);
        Row.SetFilter("Entry No", '6');
        Row.FilterGroup(4);
        Row.SetFilter("Entry No", '7');
        Row.FilterGroup(0);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%275%27', FilterPart(Row), 'filter part');
    end;

    [Test]
    procedure GetUrl_CurrentGroup4_NoFilter_WritesNoFilter()
    // CLAIM: no filter at all in current group 4 gives no filter= part.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(4);
        Assert.AreEqual('', FilterPart(Row), 'filter part');
        Row.SetFilter("Entry No", '9');
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%279%27', FilterPart(Row), 'control: a filter in the same group shows');
    end;

    [Test]
    procedure GetUrl_CurrentGroup4_FilterInGroup4_ShowsGroup4()
    // CLAIM: a filter in current group 4 is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(4);
        Row.SetFilter("Entry No", '7');
        Row.FilterGroup(4);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%277%27', FilterPart(Row), 'filter part');
    end;

    [Test]
    procedure GetUrl_CurrentGroup4_FilterInGroup0Only_NotShown()
    // CLAIM: a filter only in group 0 is not shown while the current group is 4.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(4);
        Assert.AreEqual('', FilterPart(Row), 'filter part');
        Row.FilterGroup(0);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%275%27', FilterPart(Row), 'control: the filter is set and shows in its group');
    end;

    [Test]
    procedure GetUrl_CurrentGroup4_Groups0And4SameField_ShowsGroup4()
    // CLAIM: with different values for one field in groups 0 and 4, the group 4 value is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(4);
        Row.SetFilter("Entry No", '7');
        Row.FilterGroup(4);
        Assert.AreEqual('&filter=%27Entry%20No%27%20IS%20%277%27', FilterPart(Row), 'filter part');
    end;

    [Test]
    procedure GetUrl_CurrentGroup4_Groups0And2And4DifferentFields_ShowsGroup4()
    // CLAIM: with filters in groups 0, 2 and 4 on three fields, only the group 4 filter is written.
    var
        Row: Record "SYS GetUrlGroup Row";
    begin
        Initialize();
        Row.FilterGroup(0);
        Row.SetFilter("Entry No", '5');
        Row.FilterGroup(2);
        Row.SetFilter("Code Value", 'A*');
        Row.FilterGroup(4);
        Row.SetFilter(Name, 'x*');
        Row.FilterGroup(4);
        Assert.AreEqual('&filter=%27Name%27%20IS%20%27x%2A%27', FilterPart(Row), 'filter part');
    end;
}
