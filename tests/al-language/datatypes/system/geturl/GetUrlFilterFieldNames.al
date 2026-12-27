// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Library Assert, Customer (platform table of Base Application); own objects 96750
// Probe: values observed on BC 27.5, 28.5 and 29.0 (all cells equal on the three).
// Facts: the filter= part of GetUrl(ClientType::Web, Company, ObjectType::Page, Id, Record/RecordRef, true) names a field by its
//   NAME (never its Caption, CaptionML or translated caption), doubles a quote in the name, writes an Option or Enum filter
//   as ordinals (GetFilter writes captions), and shows only the filters of the current filter group (measured: current group 0
//   or 2, other filters in groups 0, 2 and 4). Tracks al-runner issue 12253.
// BC versions: 27, 28, 29
enum 96750 "GUF Kind"
{
    Extensible = false;
    value(0; " ") { Caption = ' '; }
    value(1; Alpha) { Caption = 'First Kind'; }
    value(2; "Be ta") { Caption = 'Second''s & %'; }
}

table 96750 "GUF Row"
{
    fields
    {
        field(1; "Entry No"; Integer) { Caption = 'Entry No.'; }
        field(2; "Code Value"; Code[20]) { Caption = 'Reference'; }
        field(3; Name; Text[50]) { Caption = 'NAME'; }
        field(4; "Plain Field"; Text[50]) { }
        field(5; "It's"; Text[50]) { Caption = 'Its'; }
        field(6; "A&B"; Text[50]) { Caption = 'AB'; }
        field(7; "50% Off"; Integer) { Caption = 'Discount'; }
        field(8; Choice; Option) { OptionMembers = Alpha,"Be ta",Gamma; OptionCaption = 'First,Second''s,Third'; Caption = 'The Choice'; }
        field(9; Kind; Enum "GUF Kind") { Caption = 'The Kind'; }
        field(10; "Ml Field"; Text[50]) { CaptionML = ENU = 'Multi Language', DEU = 'Mehrsprachig'; }
        field(11; "A(B) =C?#+/:;,@$."; Text[50]) { Caption = 'Punct'; }
        field(12; "Größe"; Text[50]) { Caption = 'Size'; }
    }
    keys
    {
        key(PK; "Entry No") { Clustered = true; }
    }
}

page 96750 "GUF Rows"
{
    PageType = List;
    SourceTable = "GUF Row";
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

codeunit 96750 "GUF Filter Field Names"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Tail(Url: Text): Text
    var
        P: Integer;
    begin
        P := StrPos(Url, '?');
        if P = 0 then
            exit('noquery');
        exit(CopyStr(Url, P));
    end;

    local procedure Url(var Row: Record "GUF Row"): Text
    begin
        exit(Tail(GetUrl(ClientType::Web, 'My Company', ObjectType::Page, Page::"GUF Rows", Row, true)));
    end;

    local procedure CustomerUrl(var Customer: Record Customer): Text
    begin
        exit(Tail(GetUrl(ClientType::Web, 'My Company', ObjectType::Page, Page::"Customer List", Customer, true)));
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        Assert.AreEqual('?company=My%20Company&page=96750' + Expected, Actual, 'GetUrl filter part');
    end;

    local procedure CheckCustomer(Expected: Text; Actual: Text)
    begin
        Assert.AreEqual('?company=My%20Company&page=22' + Expected, Actual, 'GetUrl filter part');
    end;

    [Test]
    procedure GUF_PeriodCaption_WritesName()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange("Entry No", 5);
        Check('&filter=%27Entry%20No%27%20IS%20%275%27', Url(Row));
    end;

    [Test]
    procedure GUF_OtherCaption_WritesName()
    var
        Row: Record "GUF Row";
    begin
        Row.SetFilter("Code Value", 'A*');
        Check('&filter=%27Code%20Value%27%20IS%20%27A%2A%27', Url(Row));
    end;

    [Test]
    procedure GUF_ThreeFilters_WriteNames()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange("Entry No", 1, 9);
        Row.SetFilter("Code Value", 'A*');
        Row.SetRange(Name, 'x');
        Check('&filter=%27Entry%20No%27%20IS%20%271..9%27%20AND%20%27Code%20Value%27%20IS%20%27A%2A%27%20AND%20%27Name%27%20IS%20%27x%27', Url(Row));
    end;

    [Test]
    procedure GUF_CaseOnlyCaption_WritesName()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange(Name, 'x');
        Check('&filter=%27Name%27%20IS%20%27x%27', Url(Row));
    end;

    [Test]
    procedure GUF_NoCaption_WritesName()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange("Plain Field", 'x');
        Check('&filter=%27Plain%20Field%27%20IS%20%27x%27', Url(Row));
    end;

    [Test]
    procedure GUF_QuoteInName_IsDoubled()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange("It's", 'x');
        Check('&filter=%27It%27%27s%27%20IS%20%27x%27', Url(Row));
    end;

    [Test]
    procedure GUF_AmpersandInName_IsEncoded()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange("A&B", 'x');
        Check('&filter=%27A%26B%27%20IS%20%27x%27', Url(Row));
    end;

    [Test]
    procedure GUF_PercentInName_IsEncoded()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange("50% Off", 5);
        Check('&filter=%2750%25%20Off%27%20IS%20%275%27', Url(Row));
    end;

    [Test]
    procedure GUF_PunctuationInName_IsEncoded()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange("A(B) =C?#+/:;,@$.", 'x');
        Check('&filter=%27A%28B%29%20%3DC%3F%23%2B%2F%3A%3B%2C%40%24.%27%20IS%20%27x%27', Url(Row));
    end;

    [Test]
    procedure GUF_UmlautInName_IsEncoded()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange("Größe", 'x');
        Check('&filter=%27Gr%C3%B6%C3%9Fe%27%20IS%20%27x%27', Url(Row));
    end;

    [Test]
    procedure GUF_CaptionML_WritesName()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange("Ml Field", 'x');
        Check('&filter=%27Ml%20Field%27%20IS%20%27x%27', Url(Row));
    end;

    [Test]
    procedure GUF_CaptionML_German_WritesName()
    var
        Row: Record "GUF Row";
        Result: Text;
    begin
        GlobalLanguage(1031);
        Row.SetRange("Ml Field", 'x');
        Result := Url(Row);
        GlobalLanguage(1033);
        Check('&filter=%27Ml%20Field%27%20IS%20%27x%27', Result);
    end;

    [Test]
    procedure GUF_OwnCaption_German_WritesName()
    var
        Row: Record "GUF Row";
        Result: Text;
    begin
        GlobalLanguage(1031);
        Row.SetRange("Entry No", 5);
        Result := Url(Row);
        GlobalLanguage(1033);
        Check('&filter=%27Entry%20No%27%20IS%20%275%27', Result);
    end;

    [Test]
    procedure GUF_CustomerNo_German_WritesName()
    var
        Customer: Record Customer;
        Result: Text;
    begin
        GlobalLanguage(1031);
        Customer.SetRange("No.", '10000');
        Result := CustomerUrl(Customer);
        GlobalLanguage(1033);
        CheckCustomer('&filter=%27No.%27%20IS%20%2710000%27', Result);
    end;

    [Test]
    procedure GUF_CustomerEnum_German_WritesOrdinal()
    var
        Customer: Record Customer;
        Result: Text;
    begin
        GlobalLanguage(1031);
        Customer.SetRange(Blocked, Customer.Blocked::Invoice);
        Result := CustomerUrl(Customer);
        GlobalLanguage(1033);
        CheckCustomer('&filter=%27Blocked%27%20IS%20%272%27', Result);
    end;

    [Test]
    procedure GUF_CustomerEnum_TwoValues_WritesOrdinals()
    var
        Customer: Record Customer;
    begin
        Customer.SetFilter(Blocked, '%1|%2', Customer.Blocked::" ", Customer.Blocked::All);
        CheckCustomer('&filter=%27Blocked%27%20IS%20%270%7C3%27', CustomerUrl(Customer));
    end;

    [Test]
    procedure GUF_Option_Range_WritesOrdinal()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange(Choice, Row.Choice::"Be ta");
        Check('&filter=%27Choice%27%20IS%20%271%27', Url(Row));
    end;

    [Test]
    procedure GUF_Option_TwoValues_WritesOrdinals()
    var
        Row: Record "GUF Row";
    begin
        Row.SetFilter(Choice, '%1|%2', Row.Choice::Alpha, Row.Choice::Gamma);
        Check('&filter=%27Choice%27%20IS%20%270%7C2%27', Url(Row));
    end;

    [Test]
    procedure GUF_Option_ByCaption_WritesOrdinal()
    var
        Row: Record "GUF Row";
    begin
        Row.SetFilter(Choice, 'Third');
        Check('&filter=%27Choice%27%20IS%20%272%27', Url(Row));
    end;

    [Test]
    procedure GUF_Enum_Range_WritesOrdinal()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange(Kind, Row.Kind::"Be ta");
        Check('&filter=%27Kind%27%20IS%20%272%27', Url(Row));
    end;

    [Test]
    procedure GUF_Enum_NotEquals_WritesOrdinals()
    var
        Row: Record "GUF Row";
    begin
        Row.SetFilter(Kind, '<>%1&<>%2', Row.Kind::" ", Row.Kind::Alpha);
        Check('&filter=%27Kind%27%20IS%20%27%3C%3E0%26%3C%3E1%27', Url(Row));
    end;

    [Test]
    procedure GUF_Enum_BlankValue_WritesOrdinal()
    var
        Row: Record "GUF Row";
    begin
        Row.SetRange(Kind, Row.Kind::" ");
        Check('&filter=%27Kind%27%20IS%20%270%27', Url(Row));
    end;

    [Test]
    procedure GUF_Group2Filter_CurrentGroup0_NotShown()
    var
        Row: Record "GUF Row";
    begin
        Row.FilterGroup(2);
        Row.SetRange("Entry No", 5);
        Row.FilterGroup(0);
        Check('', Url(Row));
    end;

    [Test]
    procedure GUF_Groups0And2_CurrentGroup0_ShowsGroup0()
    var
        Row: Record "GUF Row";
    begin
        Row.FilterGroup(2);
        Row.SetRange("Entry No", 5);
        Row.FilterGroup(0);
        Row.SetFilter("Code Value", 'A*');
        Check('&filter=%27Code%20Value%27%20IS%20%27A%2A%27', Url(Row));
    end;

    [Test]
    procedure GUF_Groups0And2_SameField_ShowsGroup0()
    var
        Row: Record "GUF Row";
    begin
        Row.FilterGroup(2);
        Row.SetRange("Entry No", 1, 9);
        Row.FilterGroup(0);
        Row.SetRange("Entry No", 5);
        Check('&filter=%27Entry%20No%27%20IS%20%275%27', Url(Row));
    end;

    [Test]
    procedure GUF_CurrentGroup2_ShowsGroup2Only()
    var
        Row: Record "GUF Row";
    begin
        Row.SetFilter("Code Value", 'A*');
        Row.FilterGroup(2);
        Row.SetRange("Entry No", 5);
        Check('&filter=%27Entry%20No%27%20IS%20%275%27', Url(Row));
    end;

    [Test]
    procedure GUF_Group4Filter_CurrentGroup0_NotShown()
    var
        Row: Record "GUF Row";
    begin
        Row.FilterGroup(4);
        Row.SetRange("Entry No", 5);
        Row.FilterGroup(0);
        Check('', Url(Row));
    end;

    [Test]
    procedure GUF_CurrentGroup2_NoGroup0Filter_Shown()
    var
        Row: Record "GUF Row";
    begin
        Row.FilterGroup(2);
        Row.SetRange("Entry No", 5);
        Check('&filter=%27Entry%20No%27%20IS%20%275%27', Url(Row));
    end;

    [Test]
    procedure GUF_RecordRef_WritesName()
    var
        Ref: RecordRef;
        FRef: FieldRef;
    begin
        Ref.Open(Database::"GUF Row");
        FRef := Ref.Field(1);
        FRef.SetRange(5);
        Check('&filter=%27Entry%20No%27%20IS%20%275%27',
          Tail(GetUrl(ClientType::Web, 'My Company', ObjectType::Page, Page::"GUF Rows", Ref, true)));
    end;
}
