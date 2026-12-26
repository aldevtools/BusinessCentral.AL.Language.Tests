// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-lookup-method
// Scope: in-scope (Cloud). TestField.Lookup with a ModalPageHandler.
// Fixtures used: Probe Observer (codeunit 69160), SH Trace (codeunit 53001); own tables 51320 to 51321, pages 51320 to 51326, codeunit 51321
// local object: the host page type, the control's relation and type, and the lookup list are what the cells vary
// Area: Lookup() on a control that is bound to a page variable and has its own TableRelation and no OnLookup (al-runner issue 12008).
// Observe round: every test records its reading and ends with Finish().
// BC versions: 27, 28, 29

table 51320 "VLK Shade"
{
    DataClassification = SystemMetadata;
    LookupPageId = "VLK Shades";

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 51321 "VLK Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('modify');
    end;
}


page 51320 "VLK Shades"
{
    PageType = List;
    SourceTable = "VLK Shade";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
        Filters: Text;
        i: Integer;
    begin
        for i := 0 to 9 do begin
            Rec.FilterGroup(i);
            if Rec.GetFilters() <> '' then
                Filters += Format(i) + ':' + Rec.GetFilters() + ' ';
        end;
        Rec.FilterGroup(0);
        Log.Add('list open filters=' + Filters + ' lookup=' + Format(CurrPage.LookupMode()) + ' editable=' + Format(CurrPage.Editable()));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('list close ' + Format(CloseAction));
    end;
}

page 51321 "VLK Other Shades"
{
    PageType = List;
    SourceTable = "VLK Shade";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
        Filters: Text;
        i: Integer;
    begin
        for i := 0 to 9 do begin
            Rec.FilterGroup(i);
            if Rec.GetFilters() <> '' then
                Filters += Format(i) + ':' + Rec.GetFilters() + ' ';
        end;
        Rec.FilterGroup(0);
        Log.Add('list open filters=' + Filters + ' lookup=' + Format(CurrPage.LookupMode()) + ' editable=' + Format(CurrPage.Editable()));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('list close ' + Format(CloseAction));
    end;
}

page 51322 "VLK Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TableOnly; TableOnly) { ApplicationArea = All; TableRelation = "VLK Shade"; }
            field(Trig; Trig)
            {
                ApplicationArea = All;
                TableRelation = "VLK Shade"."Code";

                trigger OnValidate()
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('validate ' + Trig);
                end;

                trigger OnAfterLookup(Selected: RecordRef)
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('afterlookup ' + Format(Selected.Field(1).Value()) + ' value=' + Trig);
                end;
            }
            field(Longer; Longer) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(Shorter; Shorter) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TextVar; TextVar) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(NameRel; NameRel) { ApplicationArea = All; TableRelation = "VLK Shade".Name; }
            field(Locked; Locked) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Editable = false; }
            field(Disabled; Disabled) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Enabled = false; }
            field(OtherList; OtherList) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; LookupPageId = "VLK Other Shades"; }
        }
    }

    var
        Plain: Code[10];
        TableOnly: Code[10];
        Trig: Code[10];
        Longer: Code[20];
        Shorter: Code[3];
        TextVar: Text[50];
        NameRel: Text[30];
        Locked: Code[10];
        Disabled: Code[10];
        OtherList: Code[10];
}

page 51323 "VLK Dialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TableOnly; TableOnly) { ApplicationArea = All; TableRelation = "VLK Shade"; }
            field(Trig; Trig)
            {
                ApplicationArea = All;
                TableRelation = "VLK Shade"."Code";

                trigger OnValidate()
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('validate ' + Trig);
                end;

                trigger OnAfterLookup(Selected: RecordRef)
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('afterlookup ' + Format(Selected.Field(1).Value()) + ' value=' + Trig);
                end;
            }
            field(Longer; Longer) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(Shorter; Shorter) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TextVar; TextVar) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(NameRel; NameRel) { ApplicationArea = All; TableRelation = "VLK Shade".Name; }
            field(Locked; Locked) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Editable = false; }
            field(Disabled; Disabled) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Enabled = false; }
            field(OtherList; OtherList) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; LookupPageId = "VLK Other Shades"; }
        }
    }

    var
        Plain: Code[10];
        TableOnly: Code[10];
        Trig: Code[10];
        Longer: Code[20];
        Shorter: Code[3];
        TextVar: Text[50];
        NameRel: Text[30];
        Locked: Code[10];
        Disabled: Code[10];
        OtherList: Code[10];
}

page 51324 "VLK Source Card"
{
    PageType = Card;
    SourceTable = "VLK Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TableOnly; TableOnly) { ApplicationArea = All; TableRelation = "VLK Shade"; }
            field(Trig; Trig)
            {
                ApplicationArea = All;
                TableRelation = "VLK Shade"."Code";

                trigger OnValidate()
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('validate ' + Trig);
                end;

                trigger OnAfterLookup(Selected: RecordRef)
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('afterlookup ' + Format(Selected.Field(1).Value()) + ' value=' + Trig);
                end;
            }
            field(Longer; Longer) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(Shorter; Shorter) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TextVar; TextVar) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(NameRel; NameRel) { ApplicationArea = All; TableRelation = "VLK Shade".Name; }
            field(Locked; Locked) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Editable = false; }
            field(Disabled; Disabled) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Enabled = false; }
            field(OtherList; OtherList) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; LookupPageId = "VLK Other Shades"; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('host get');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('host curr');
    end;

    var
        Plain: Code[10];
        TableOnly: Code[10];
        Trig: Code[10];
        Longer: Code[20];
        Shorter: Code[3];
        TextVar: Text[50];
        NameRel: Text[30];
        Locked: Code[10];
        Disabled: Code[10];
        OtherList: Code[10];
}

page 51325 "VLK Sheet"
{
    PageType = Worksheet;
    SourceTable = "VLK Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TableOnly; TableOnly) { ApplicationArea = All; TableRelation = "VLK Shade"; }
            field(Trig; Trig)
            {
                ApplicationArea = All;
                TableRelation = "VLK Shade"."Code";

                trigger OnValidate()
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('validate ' + Trig);
                end;

                trigger OnAfterLookup(Selected: RecordRef)
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('afterlookup ' + Format(Selected.Field(1).Value()) + ' value=' + Trig);
                end;
            }
            field(Longer; Longer) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(Shorter; Shorter) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TextVar; TextVar) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(NameRel; NameRel) { ApplicationArea = All; TableRelation = "VLK Shade".Name; }
            field(Locked; Locked) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Editable = false; }
            field(Disabled; Disabled) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Enabled = false; }
            field(OtherList; OtherList) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; LookupPageId = "VLK Other Shades"; }
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('host get');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('host curr');
    end;

    var
        Plain: Code[10];
        TableOnly: Code[10];
        Trig: Code[10];
        Longer: Code[20];
        Shorter: Code[3];
        TextVar: Text[50];
        NameRel: Text[30];
        Locked: Code[10];
        Disabled: Code[10];
        OtherList: Code[10];
}

page 51326 "VLK Held Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Plain; Plain) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TableOnly; TableOnly) { ApplicationArea = All; TableRelation = "VLK Shade"; }
            field(Trig; Trig)
            {
                ApplicationArea = All;
                TableRelation = "VLK Shade"."Code";

                trigger OnValidate()
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('validate ' + Trig);
                end;

                trigger OnAfterLookup(Selected: RecordRef)
                var
                    Log: Codeunit "SH Trace";
                begin
                    Log.Add('afterlookup ' + Format(Selected.Field(1).Value()) + ' value=' + Trig);
                end;
            }
            field(Longer; Longer) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(Shorter; Shorter) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(TextVar; TextVar) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; }
            field(NameRel; NameRel) { ApplicationArea = All; TableRelation = "VLK Shade".Name; }
            field(Locked; Locked) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Editable = false; }
            field(Disabled; Disabled) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; Enabled = false; }
            field(OtherList; OtherList) { ApplicationArea = All; TableRelation = "VLK Shade"."Code"; LookupPageId = "VLK Other Shades"; }
        }
    }

    trigger OnOpenPage()
    begin
        Plain := 'RED';
        Trig := 'RED';
    end;

    var
        Plain: Code[10];
        TableOnly: Code[10];
        Trig: Code[10];
        Longer: Code[20];
        Shorter: Code[3];
        TextVar: Text[50];
        NameRel: Text[30];
        Locked: Code[10];
        Disabled: Code[10];
        OtherList: Code[10];
}

codeunit 51321 "VLK Variable Lookup"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Act: Text;
        Seen: Text;

    local procedure Initialize()
    var
        Shade: Record "VLK Shade";
        Host: Record "VLK Host";
    begin
        Shade.DeleteAll();
        Host.DeleteAll();
        AddShade('BLUE', 'Sky');
        AddShade('RED', 'Fire');
        AddShade('TEAL', 'Sea');
        Host."No." := 'H1';
        Host.Insert();
        Log.Reset();
        Clear(Observer);
        Seen := '';
        Act := '';
    end;

    local procedure AddShade(NewCode: Code[10]; NewName: Text[30])
    var
        Shade: Record "VLK Shade";
    begin
        Shade."Code" := NewCode;
        Shade.Name := NewName;
        Shade.Insert();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Plain_Ok1()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok1';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Plain_Ok1', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Plain_Ok2()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Plain_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Plain_Cancel()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'cancel';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Plain_Cancel', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Plain_Close()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'close';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Plain_Close', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Plain_Return()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'return';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Plain_Return', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Plain_OkTwice()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Plain_OkTwice', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Plain_View()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenViewCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Plain_View', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Plain_New()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenNewCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Plain_New', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Plain_NoRows()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        DeleteShades();
        Act := 'okhere';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Plain_NoRows', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_TableOnly_Ok2()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardTableOnly(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.TableOnly.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_TableOnly_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Trig_Ok2()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardTrig(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Trig.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Trig_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Trig_Cancel()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'cancel';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardTrig(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Trig.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Trig_Cancel', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Longer_Ok2()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardLonger(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Longer.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Longer_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Shorter_Ok1()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok1';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardShorter(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Shorter.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Shorter_Ok1', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Shorter_Ok2()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardShorter(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Shorter.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Shorter_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_TextVar_Ok2()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardTextVar(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.TextVar.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_TextVar_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_NameRel_Ok2()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardNameRel(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.NameRel.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_NameRel_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Locked_Ok2()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardLocked(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Locked.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Locked_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Card_Disabled_Ok2()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardDisabled(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Disabled.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_Disabled_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PickOther')]
    procedure Card_OtherList_Ok2()
    var
        P: TestPage "VLK Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupCardOtherList(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.OtherList.Value();
        if not CloseCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Card_OtherList_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Dialog_Plain_Ok2()
    var
        P: TestPage "VLK Dialog";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditDialog(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupDialogPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseDialog(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Dialog_Plain_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Dialog_Trig_Ok2()
    var
        P: TestPage "VLK Dialog";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditDialog(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupDialogTrig(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Trig.Value();
        if not CloseDialog(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Dialog_Trig_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Source_Plain_Ok2()
    var
        P: TestPage "VLK Source Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditSourceCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupSourceCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseSourceCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Source_Plain_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Source_Trig_Ok2()
    var
        P: TestPage "VLK Source Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditSourceCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupSourceCardTrig(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Trig.Value();
        if not CloseSourceCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Source_Trig_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Source_Plain_View()
    var
        P: TestPage "VLK Source Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenViewSourceCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupSourceCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseSourceCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Source_Plain_View', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Sheet_Plain_Ok2()
    var
        P: TestPage "VLK Sheet";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditSheet(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupSheetPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseSheet(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Sheet_Plain_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Sheet_Trig_Ok2()
    var
        P: TestPage "VLK Sheet";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'ok2';
        if not OpenEditSheet(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupSheetTrig(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Trig.Value();
        if not CloseSheet(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Sheet_Trig_Ok2', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Held_Ok1()
    var
        P: TestPage "VLK Held Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'okhere';
        if not OpenEditHeldCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupHeldCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseHeldCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Held_Ok1', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Held_Trig()
    var
        P: TestPage "VLK Held Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'okhere';
        if not OpenEditHeldCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupHeldCardTrig(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Trig.Value();
        if not CloseHeldCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Held_Trig', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Pick')]
    procedure Held_Cancel()
    var
        P: TestPage "VLK Held Card";
        Outcome: Text;
        Value: Text;
    begin
        Initialize();
        Act := 'cancel';
        if not OpenEditHeldCard(P) then
            Outcome := 'open ' + GetLastErrorText() + ',';
        ClearLastError();
        if TryLookupHeldCardPlain(P) then
            Outcome += 'ok,'
        else
            Outcome += GetLastErrorText() + ',';
        Value := P.Plain.Value();
        if not CloseHeldCard(P) then
            Outcome += ' close ' + GetLastErrorText();
        Observer.Observe('Held_Cancel', 'outcome=' + Outcome + ' value=' + Value + ' list=' + Seen + ' log=' + Log.Joined());
        Observer.Finish();
    end;

    [ModalPageHandler]
    procedure Pick(var L: TestPage "VLK Shades")
    var
        At: Text;
        Rows: Text;
    begin
        if not TryReadPick(L, At) then
            At := 'error ' + GetLastErrorText();
        if L.First() then
            repeat
                Rows += L."Code".Value() + ',';
            until not L.Next();
        Seen += 'at=' + At + ' rows=' + Rows + ' editable=' + Format(L.Editable()) + ';';
        case Act of
            'ok1':
                begin
                    L.First();
                    L.OK().Invoke();
                end;
            'ok2':
                begin
                    L.First();
                    L.Next();
                    L.OK().Invoke();
                end;
            'okhere':
                if not TryOkPick(L) then
                    Seen += 'ok error ' + GetLastErrorText() + ';';
            'cancel':
                begin
                    L.First();
                    L.Next();
                    L.Cancel().Invoke();
                end;
            'close':
                begin
                    L.First();
                    L.Next();
                    L.Close();
                end;
            'return':
                begin
                    L.First();
                    L.Next();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryOkPick(var L: TestPage "VLK Shades")
    begin
        L.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PickOther(var L: TestPage "VLK Other Shades")
    var
        At: Text;
        Rows: Text;
    begin
        if not TryReadPickOther(L, At) then
            At := 'error ' + GetLastErrorText();
        if L.First() then
            repeat
                Rows += L."Code".Value() + ',';
            until not L.Next();
        Seen += 'at=' + At + ' rows=' + Rows + ' editable=' + Format(L.Editable()) + ';';
        case Act of
            'ok1':
                begin
                    L.First();
                    L.OK().Invoke();
                end;
            'ok2':
                begin
                    L.First();
                    L.Next();
                    L.OK().Invoke();
                end;
            'okhere':
                if not TryOkPickOther(L) then
                    Seen += 'ok error ' + GetLastErrorText() + ';';
            'cancel':
                begin
                    L.First();
                    L.Next();
                    L.Cancel().Invoke();
                end;
            'close':
                begin
                    L.First();
                    L.Next();
                    L.Close();
                end;
            'return':
                begin
                    L.First();
                    L.Next();
                end;
        end;
    end;

    [TryFunction]
    local procedure TryOkPickOther(var L: TestPage "VLK Other Shades")
    begin
        L.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryLookupCardPlain(var P: TestPage "VLK Card")
    begin
        P.Plain.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardTableOnly(var P: TestPage "VLK Card")
    begin
        P.TableOnly.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardTrig(var P: TestPage "VLK Card")
    begin
        P.Trig.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardLonger(var P: TestPage "VLK Card")
    begin
        P.Longer.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardShorter(var P: TestPage "VLK Card")
    begin
        P.Shorter.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardTextVar(var P: TestPage "VLK Card")
    begin
        P.TextVar.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardNameRel(var P: TestPage "VLK Card")
    begin
        P.NameRel.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardLocked(var P: TestPage "VLK Card")
    begin
        P.Locked.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardDisabled(var P: TestPage "VLK Card")
    begin
        P.Disabled.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupCardOtherList(var P: TestPage "VLK Card")
    begin
        P.OtherList.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupDialogPlain(var P: TestPage "VLK Dialog")
    begin
        P.Plain.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupDialogTrig(var P: TestPage "VLK Dialog")
    begin
        P.Trig.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupSourceCardPlain(var P: TestPage "VLK Source Card")
    begin
        P.Plain.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupSourceCardTrig(var P: TestPage "VLK Source Card")
    begin
        P.Trig.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupSheetPlain(var P: TestPage "VLK Sheet")
    begin
        P.Plain.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupSheetTrig(var P: TestPage "VLK Sheet")
    begin
        P.Trig.Lookup();
    end;

    [TryFunction]
    local procedure TryLookupHeldCardPlain(var P: TestPage "VLK Held Card")
    begin
        P.Plain.Lookup();
    end;

    [TryFunction]
    local procedure TryReadPick(var L: TestPage "VLK Shades"; var At: Text)
    begin
        At := L."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadPickOther(var L: TestPage "VLK Other Shades"; var At: Text)
    begin
        At := L."Code".Value();
    end;

    [TryFunction]
    local procedure CloseCard(var P: TestPage "VLK Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure CloseDialog(var P: TestPage "VLK Dialog")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure CloseHeldCard(var P: TestPage "VLK Held Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure CloseSheet(var P: TestPage "VLK Sheet")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure CloseSourceCard(var P: TestPage "VLK Source Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure OpenEditCard(var P: TestPage "VLK Card")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure OpenEditDialog(var P: TestPage "VLK Dialog")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure OpenEditHeldCard(var P: TestPage "VLK Held Card")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure OpenEditSheet(var P: TestPage "VLK Sheet")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure OpenEditSourceCard(var P: TestPage "VLK Source Card")
    begin
        P.OpenEdit();
    end;

    [TryFunction]
    local procedure OpenNewCard(var P: TestPage "VLK Card")
    begin
        P.OpenNew();
    end;

    [TryFunction]
    local procedure OpenViewCard(var P: TestPage "VLK Card")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure OpenViewSourceCard(var P: TestPage "VLK Source Card")
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryLookupHeldCardTrig(var P: TestPage "VLK Held Card")
    begin
        P.Trig.Lookup();
    end;

    local procedure DeleteShades()
    var
        Shade: Record "VLK Shade";
    begin
        Shade.DeleteAll();
    end;
}
