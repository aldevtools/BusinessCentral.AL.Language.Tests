// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 89860 to 89862, codeunits 89863 and 89864, pages 89865 to 89868, table extension 89871, page extension 89872, test codeunits 89869 and 89870
// Probe: from al-runner issue 8469 (a CaptionClass expression of the form '1,5,,' + <text read through UserId>, area 1, refused at a page open).
// Facts: expressions that read the signed-in user (UserId, UpperCase(UserId), a codeunit that returns UserId, a table lookup by
//   UpperCase(UserId) as the reporter's setup does) in a table CaptionClass resolve to the text after the third comma of the area 1 text
//   ('1,5,,U=' + UserId gives 'U=' + the user); area 3 gives the text after its comma and the plain form the whole text. The user is the same on every route and for
//   every run of the expression, with an empty record and with a row: FieldCaption, RecordRef open and GetTable FieldRef.Caption, a
//   temporary record, a Card and a List control (OpenView, OpenEdit, OpenNew, with rows and without), a control with its own CaptionClass
//   on the page, a field of a table extension on a page extension, and a modal list run with a handler. The virtual table Field gives the
//   field names, not the captions. The expression runs for every FieldCaption read (a change of the setup row shows at the next read); a
//   page evaluates it at the open: a change while the page is open does not show, a reopen shows it. Run counts of one field on one page
//   open: Card 8 with an empty record and 1 with the row, List 7 and 1, none on Close; FieldCaption 1 run, FieldRef.Caption 1 run; no
//   run saw another user. The tests do not tell whether the user's name keeps its case (the user of the run is in upper case).
//   The values are the same on 27.5, 28.5 and 29.0.
// Neighbours: SxCaptionClassCount.al counts how often an expression runs on a page open; CaptionExpressionPlainText.al pins the plain text forms.
// BC versions: 27, 28, 29

table 89860 "LT UY Setup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "User ID"; Code[50]) { }
        field(2; "Column Caption"; Text[80]) { }
    }

    keys { key(PK; "User ID") { Clustered = true; } }
}

table 89861 "LT UY Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Direct; Integer) { CaptionClass = '1,5,,U=' + UserId; }
        field(3; Upper; Integer) { CaptionClass = '1,5,,U=' + UpperCase(UserId); }
        field(4; ViaHelper; Integer) { CaptionClass = '1,5,,U=' + WhoAmIHelper(); }
        field(5; FromSetup; Integer) { CaptionClass = '1,5,,' + SetupCaption('1'); }
        field(6; Area3; Integer) { CaptionClass = '3,U=' + UserId; }
        field(7; Plain; Integer) { CaptionClass = 'U=' + UserId; }
        field(8; Literal; Integer) { CaptionClass = '1,5,,Lit'; }
    }

    keys { key(PK; Id) { Clustered = true; } }

    local procedure WhoAmIHelper(): Text
    var
        Helper: Codeunit "LT UY Helper";
    begin
        exit(Helper.WhoAmI());
    end;

    local procedure SetupCaption(ColumnNo: Text): Text
    var
        Setup: Record "LT UY Setup";
    begin
        if Setup.Get(UpperCase(UserId)) then
            exit(Setup."Column Caption" + ' ' + ColumnNo);
        exit('Column ' + ColumnNo);
    end;
}

// Same expression as Direct, with a log: the log counts the runs with an empty record and with a row, and the runs that saw another user.
table 89862 "LT UY Counted"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Counted; Integer) { CaptionClass = '1,5,,U=' + Seen(); }
    }

    keys { key(PK; Id) { Clustered = true; } }

    local procedure Seen(): Text
    var
        Log: Codeunit "LT UY Log";
    begin
        Log.Hit(Id, UserId);
        exit(UserId);
    end;
}

codeunit 89863 "LT UY Log"
{
    SingleInstance = true;

    var
        TestUser: Text;
        EmptyRuns: Integer;
        RowRuns: Integer;
        OtherUserRuns: Integer;

    procedure Start(User: Text)
    begin
        TestUser := User;
        EmptyRuns := 0;
        RowRuns := 0;
        OtherUserRuns := 0;
    end;

    procedure Hit(RowId: Integer; User: Text)
    begin
        if RowId = 0 then
            EmptyRuns += 1
        else
            RowRuns += 1;
        if User <> TestUser then
            OtherUserRuns += 1;
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := 'empty=' + Format(EmptyRuns) + ' rows=' + Format(RowRuns) + ' otheruser=' + Format(OtherUserRuns);
        EmptyRuns := 0;
        RowRuns := 0;
        OtherUserRuns := 0;
        exit(Result);
    end;
}

codeunit 89864 "LT UY Helper"
{
    procedure WhoAmI(): Text
    begin
        exit(UserId);
    end;
}

page 89865 "LT UY Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT UY Line";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Direct; Rec.Direct) { ApplicationArea = All; }
                field(Upper; Rec.Upper) { ApplicationArea = All; }
                field(ViaHelper; Rec.ViaHelper) { ApplicationArea = All; }
                field(FromSetup; Rec.FromSetup) { ApplicationArea = All; }
                field(Area3; Rec.Area3) { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Literal; Rec.Literal) { ApplicationArea = All; }
                field(OnPage; Rec.Id)
                {
                    ApplicationArea = All;
                    CaptionClass = '1,5,,U=' + PageWho();
                }
            }
        }
    }

    local procedure PageWho(): Text
    begin
        exit(UserId);
    end;
}

page 89866 "LT UY List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT UY Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Direct; Rec.Direct) { ApplicationArea = All; }
                field(Upper; Rec.Upper) { ApplicationArea = All; }
                field(ViaHelper; Rec.ViaHelper) { ApplicationArea = All; }
                field(FromSetup; Rec.FromSetup) { ApplicationArea = All; }
                field(Area3; Rec.Area3) { ApplicationArea = All; }
                field(Plain; Rec.Plain) { ApplicationArea = All; }
                field(Literal; Rec.Literal) { ApplicationArea = All; }
                field(OnPage; Rec.Id)
                {
                    ApplicationArea = All;
                    CaptionClass = '1,5,,U=' + PageWho();
                }
            }
        }
    }

    local procedure PageWho(): Text
    begin
        exit(UserId);
    end;
}

page 89867 "LT UY Counted Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT UY Counted";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Counted; Rec.Counted) { ApplicationArea = All; }
            }
        }
    }
}

page 89868 "LT UY Counted List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT UY Counted";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Counted; Rec.Counted) { ApplicationArea = All; }
            }
        }
    }
}

tableextension 89871 "LT UY Line Ext" extends "LT UY Line"
{
    fields
    {
        field(89871; ExtDirect; Integer) { CaptionClass = '1,5,,U=' + UserId; }
    }
}

pageextension 89872 "LT UY Card Ext" extends "LT UY Card"
{
    layout
    {
        addlast(General)
        {
            field(ExtDirect; Rec.ExtDirect) { ApplicationArea = All; }
        }
    }
}

codeunit 89869 "LT UY CaptionClass UserId"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // The tests of a codeunit share one transaction history: each starts from empty tables.
    local procedure CleanUp()
    var
        Line: Record "LT UY Line";
        Setup: Record "LT UY Setup";
    begin
        Line.DeleteAll();
        Setup.DeleteAll();
    end;

    // The caption with the user's name (in upper case and as typed) replaced by one placeholder; CaseOfTheUser tells the two apart.
    local procedure Shape(Caption: Text): Text
    begin
        if UserId() = '' then
            exit(Caption);
        Caption := Caption.Replace(UpperCase(UserId()), '<UserId>');
        exit(Caption.Replace(UserId(), '<UserId>'));
    end;

    local procedure SeedSetup()
    var
        Setup: Record "LT UY Setup";
    begin
        Setup."User ID" := CopyStr(UpperCase(UserId()), 1, MaxStrLen(Setup."User ID"));
        Setup."Column Caption" := 'Colour';
        Setup.Insert();
    end;

    local procedure SeedLine(No: Integer)
    var
        Line: Record "LT UY Line";
    begin
        Line.Id := No;
        Line.Insert();
    end;

    local procedure RecordCaptions(Prefix: Text; var Line: Record "LT UY Line")
    begin
        Observer.Observe(Prefix + '.Direct', Shape(Line.FieldCaption(Direct)));
        Observer.Observe(Prefix + '.Upper', Shape(Line.FieldCaption(Upper)));
        Observer.Observe(Prefix + '.ViaHelper', Shape(Line.FieldCaption(ViaHelper)));
        Observer.Observe(Prefix + '.FromSetup', Shape(Line.FieldCaption(FromSetup)));
        Observer.Observe(Prefix + '.Area3', Shape(Line.FieldCaption(Area3)));
        Observer.Observe(Prefix + '.Plain', Shape(Line.FieldCaption(Plain)));
        Observer.Observe(Prefix + '.Literal', Shape(Line.FieldCaption(Literal)));
    end;

    local procedure RefCaptions(Prefix: Text; var Ref: RecordRef)
    var
        FieldNo: Integer;
    begin
        for FieldNo := 2 to 8 do
            Observer.Observe(Prefix + '.f' + Format(FieldNo), Shape(Ref.Field(FieldNo).Caption()));
    end;

    local procedure CardCaptions(Prefix: Text; var Card: TestPage "LT UY Card")
    begin
        Observer.Observe(Prefix + '.Direct', Shape(Card.Direct.Caption()));
        Observer.Observe(Prefix + '.Upper', Shape(Card.Upper.Caption()));
        Observer.Observe(Prefix + '.ViaHelper', Shape(Card.ViaHelper.Caption()));
        Observer.Observe(Prefix + '.FromSetup', Shape(Card.FromSetup.Caption()));
        Observer.Observe(Prefix + '.Area3', Shape(Card.Area3.Caption()));
        Observer.Observe(Prefix + '.Plain', Shape(Card.Plain.Caption()));
        Observer.Observe(Prefix + '.Literal', Shape(Card.Literal.Caption()));
        Observer.Observe(Prefix + '.OnPage', Shape(Card.OnPage.Caption()));
    end;

    local procedure ListCaptions(Prefix: Text; var List: TestPage "LT UY List")
    begin
        Observer.Observe(Prefix + '.Direct', Shape(List.Direct.Caption()));
        Observer.Observe(Prefix + '.Upper', Shape(List.Upper.Caption()));
        Observer.Observe(Prefix + '.ViaHelper', Shape(List.ViaHelper.Caption()));
        Observer.Observe(Prefix + '.FromSetup', Shape(List.FromSetup.Caption()));
        Observer.Observe(Prefix + '.Area3', Shape(List.Area3.Caption()));
        Observer.Observe(Prefix + '.Plain', Shape(List.Plain.Caption()));
        Observer.Observe(Prefix + '.Literal', Shape(List.Literal.Caption()));
        Observer.Observe(Prefix + '.OnPage', Shape(List.OnPage.Caption()));
    end;

    // Whether the user's name keeps its case in Direct and is upper case in Upper, whatever the case of the user of the run.
    [Test]
    procedure UY_CaseOfTheUser()
    var
        Line: Record "LT UY Line";
        Card: TestPage "LT UY Card";
        List: TestPage "LT UY List";
        Ref: RecordRef;
    begin
        CleanUp();
        SeedLine(1);
        Observer.Observe('fieldcaption.Direct', Format(Line.FieldCaption(Direct) = 'U=' + UserId()));
        Observer.Observe('fieldcaption.Upper', Format(Line.FieldCaption(Upper) = 'U=' + UpperCase(UserId())));
        Ref.Open(Database::"LT UY Line");
        Observer.Observe('fieldref.Direct', Format(Ref.Field(2).Caption() = 'U=' + UserId()));
        Observer.Observe('fieldref.Upper', Format(Ref.Field(3).Caption() = 'U=' + UpperCase(UserId())));
        Card.OpenView();
        Observer.Observe('card.Direct', Format(Card.Direct.Caption() = 'U=' + UserId()));
        Observer.Observe('card.Upper', Format(Card.Upper.Caption() = 'U=' + UpperCase(UserId())));
        Observer.Observe('card.OnPage', Format(Card.OnPage.Caption() = 'U=' + UserId()));
        List.OpenView();
        Observer.Observe('list.Direct', Format(List.Direct.Caption() = 'U=' + UserId()));
        Observer.Observe('list.Upper', Format(List.Upper.Caption() = 'U=' + UpperCase(UserId())));
        Observer.Observe('list.OnPage', Format(List.OnPage.Caption() = 'U=' + UserId()));
        Observer.Expect('fieldcaption.Direct', 'Yes');
        Observer.Expect('fieldcaption.Upper', 'Yes');
        Observer.Expect('fieldref.Direct', 'Yes');
        Observer.Expect('fieldref.Upper', 'Yes');
        Observer.Expect('card.Direct', 'Yes');
        Observer.Expect('card.Upper', 'Yes');
        Observer.Expect('card.OnPage', 'Yes');
        Observer.Expect('list.Direct', 'Yes');
        Observer.Expect('list.Upper', 'Yes');
        Observer.Expect('list.OnPage', 'Yes');
        Observer.Verify();
    end;

    // Environment data (the case of the user of the run): recorded, not asserted.
    [Test]
    procedure UY_EnvData_CaseOfUserName()
    begin
        CleanUp();
        Observer.Observe('userIsUpperCase', Format(UserId() = UpperCase(UserId())));
        Observer.Discard(); // tier dependent: recorded in the manifest, not asserted
    end;

    [Test]
    procedure UY_FieldCaption_NoSetup()
    var
        Line: Record "LT UY Line";
    begin
        CleanUp();
        RecordCaptions('empty', Line);
        SeedLine(1);
        Line.Get(1);
        RecordCaptions('row', Line);
        Observer.Expect('empty.Direct', 'U=<UserId>');
        Observer.Expect('empty.Upper', 'U=<UserId>');
        Observer.Expect('empty.ViaHelper', 'U=<UserId>');
        Observer.Expect('empty.FromSetup', 'Column 1');
        Observer.Expect('empty.Area3', 'U=<UserId>');
        Observer.Expect('empty.Plain', 'U=<UserId>');
        Observer.Expect('empty.Literal', 'Lit');
        Observer.Expect('row.Direct', 'U=<UserId>');
        Observer.Expect('row.Upper', 'U=<UserId>');
        Observer.Expect('row.ViaHelper', 'U=<UserId>');
        Observer.Expect('row.FromSetup', 'Column 1');
        Observer.Expect('row.Area3', 'U=<UserId>');
        Observer.Expect('row.Plain', 'U=<UserId>');
        Observer.Expect('row.Literal', 'Lit');
        Observer.Verify();
    end;

    [Test]
    procedure UY_FieldCaption_Setup()
    var
        Line: Record "LT UY Line";
    begin
        CleanUp();
        SeedSetup();
        RecordCaptions('empty', Line);
        SeedLine(1);
        Line.Get(1);
        RecordCaptions('row', Line);
        Observer.Expect('empty.Direct', 'U=<UserId>');
        Observer.Expect('empty.Upper', 'U=<UserId>');
        Observer.Expect('empty.ViaHelper', 'U=<UserId>');
        Observer.Expect('empty.FromSetup', 'Colour 1');
        Observer.Expect('empty.Area3', 'U=<UserId>');
        Observer.Expect('empty.Plain', 'U=<UserId>');
        Observer.Expect('empty.Literal', 'Lit');
        Observer.Expect('row.Direct', 'U=<UserId>');
        Observer.Expect('row.Upper', 'U=<UserId>');
        Observer.Expect('row.ViaHelper', 'U=<UserId>');
        Observer.Expect('row.FromSetup', 'Colour 1');
        Observer.Expect('row.Area3', 'U=<UserId>');
        Observer.Expect('row.Plain', 'U=<UserId>');
        Observer.Expect('row.Literal', 'Lit');
        Observer.Verify();
    end;

    [Test]
    procedure UY_FieldCaption_Temporary()
    var
        Line: Record "LT UY Line" temporary;
    begin
        CleanUp();
        SeedSetup();
        RecordCaptions('temp', Line);
        Observer.Expect('temp.Direct', 'U=<UserId>');
        Observer.Expect('temp.Upper', 'U=<UserId>');
        Observer.Expect('temp.ViaHelper', 'U=<UserId>');
        Observer.Expect('temp.FromSetup', 'Colour 1');
        Observer.Expect('temp.Area3', 'U=<UserId>');
        Observer.Expect('temp.Plain', 'U=<UserId>');
        Observer.Expect('temp.Literal', 'Lit');
        Observer.Verify();
    end;

    [Test]
    procedure UY_FieldCaption_SetupChangedBetweenReads()
    var
        Line: Record "LT UY Line";
        Setup: Record "LT UY Setup";
    begin
        CleanUp();
        SeedSetup();
        Observer.Observe('before', Shape(Line.FieldCaption(FromSetup)));
        Setup.Get(UpperCase(UserId()));
        Setup."Column Caption" := 'Changed';
        Setup.Modify();
        Observer.Observe('after', Shape(Line.FieldCaption(FromSetup)));
        Setup.Delete();
        Observer.Observe('deleted', Shape(Line.FieldCaption(FromSetup)));
        Observer.Expect('before', 'Colour 1');
        Observer.Expect('after', 'Changed 1');
        Observer.Expect('deleted', 'Column 1');
        Observer.Verify();
    end;

    [Test]
    procedure UY_FieldRefCaption_NoSetup()
    var
        Line: Record "LT UY Line";
        Ref: RecordRef;
    begin
        CleanUp();
        Ref.Open(Database::"LT UY Line");
        RefCaptions('open', Ref);
        Ref.Close();
        SeedLine(1);
        Line.Get(1);
        Ref.GetTable(Line);
        RefCaptions('gettable', Ref);
        Observer.Expect('open.f2', 'U=<UserId>');
        Observer.Expect('open.f3', 'U=<UserId>');
        Observer.Expect('open.f4', 'U=<UserId>');
        Observer.Expect('open.f5', 'Column 1');
        Observer.Expect('open.f6', 'U=<UserId>');
        Observer.Expect('open.f7', 'U=<UserId>');
        Observer.Expect('open.f8', 'Lit');
        Observer.Expect('gettable.f2', 'U=<UserId>');
        Observer.Expect('gettable.f3', 'U=<UserId>');
        Observer.Expect('gettable.f4', 'U=<UserId>');
        Observer.Expect('gettable.f5', 'Column 1');
        Observer.Expect('gettable.f6', 'U=<UserId>');
        Observer.Expect('gettable.f7', 'U=<UserId>');
        Observer.Expect('gettable.f8', 'Lit');
        Observer.Verify();
    end;

    [Test]
    procedure UY_FieldRefCaption_Setup()
    var
        Line: Record "LT UY Line";
        Ref: RecordRef;
    begin
        CleanUp();
        SeedSetup();
        Ref.Open(Database::"LT UY Line");
        RefCaptions('open', Ref);
        Ref.Close();
        SeedLine(1);
        Line.Get(1);
        Ref.GetTable(Line);
        RefCaptions('gettable', Ref);
        Observer.Expect('open.f2', 'U=<UserId>');
        Observer.Expect('open.f3', 'U=<UserId>');
        Observer.Expect('open.f4', 'U=<UserId>');
        Observer.Expect('open.f5', 'Colour 1');
        Observer.Expect('open.f6', 'U=<UserId>');
        Observer.Expect('open.f7', 'U=<UserId>');
        Observer.Expect('open.f8', 'Lit');
        Observer.Expect('gettable.f2', 'U=<UserId>');
        Observer.Expect('gettable.f3', 'U=<UserId>');
        Observer.Expect('gettable.f4', 'U=<UserId>');
        Observer.Expect('gettable.f5', 'Colour 1');
        Observer.Expect('gettable.f6', 'U=<UserId>');
        Observer.Expect('gettable.f7', 'U=<UserId>');
        Observer.Expect('gettable.f8', 'Lit');
        Observer.Verify();
    end;

    [Test]
    procedure UY_FieldVirtualTable_Setup()
    var
        Fld: Record Field;
    begin
        CleanUp();
        SeedSetup();
        Fld.SetRange(TableNo, Database::"LT UY Line");
        Fld.SetRange("No.", 2, 8);
        Fld.FindSet();
        repeat
            Observer.Observe('field' + Format(Fld."No."), Shape(Fld."Field Caption"));
        until Fld.Next() = 0;
        Observer.Expect('field2', 'Direct');
        Observer.Expect('field3', 'Upper');
        Observer.Expect('field4', 'ViaHelper');
        Observer.Expect('field5', 'FromSetup');
        Observer.Expect('field6', 'Area3');
        Observer.Expect('field7', 'Plain');
        Observer.Expect('field8', 'Literal');
        Observer.Verify();
    end;

    [Test]
    procedure UY_CaptionClassTranslate()
    begin
        CleanUp();
        Observer.Observe('area1type5', Shape(CaptionClassTranslate('1,5,,U=' + UserId())));
        Observer.Observe('area3', Shape(CaptionClassTranslate('3,U=' + UserId())));
        Observer.Expect('area1type5', 'U=<UserId>');
        Observer.Expect('area3', 'U=<UserId>');
        Observer.Verify();
    end;

    [Test]
    procedure UY_Extension_Field()
    var
        Line: Record "LT UY Line";
        Card: TestPage "LT UY Card";
        Ref: RecordRef;
    begin
        CleanUp();
        SeedLine(1);
        Observer.Observe('fieldcaption', Shape(Line.FieldCaption(ExtDirect)));
        Ref.Open(Database::"LT UY Line");
        Observer.Observe('fieldref', Shape(Ref.Field(89871).Caption()));
        Card.OpenView();
        Observer.Observe('card', Shape(Card.ExtDirect.Caption()));
        Observer.Expect('fieldcaption', 'U=<UserId>');
        Observer.Expect('fieldref', 'U=<UserId>');
        Observer.Expect('card', 'U=<UserId>');
        Observer.Verify();
    end;

    [Test]
    procedure UY_Card_NoSetup()
    var
        Card: TestPage "LT UY Card";
        Line: Record "LT UY Line";
    begin
        CleanUp();
        SeedLine(1);
        Card.OpenView();
        CardCaptions('view', Card);
        Card.Close();
        Card.OpenEdit();
        CardCaptions('edit', Card);
        Line.Init();
        Observer.Observe('afterOpen.Direct', Shape(Line.FieldCaption(Direct)));
        Card.Close();
        Card.OpenNew();
        CardCaptions('new', Card);
        Observer.Expect('view.Direct', 'U=<UserId>');
        Observer.Expect('view.Upper', 'U=<UserId>');
        Observer.Expect('view.ViaHelper', 'U=<UserId>');
        Observer.Expect('view.FromSetup', 'Column 1');
        Observer.Expect('view.Area3', 'U=<UserId>');
        Observer.Expect('view.Plain', 'U=<UserId>');
        Observer.Expect('view.Literal', 'Lit');
        Observer.Expect('view.OnPage', 'U=<UserId>');
        Observer.Expect('edit.Direct', 'U=<UserId>');
        Observer.Expect('edit.Upper', 'U=<UserId>');
        Observer.Expect('edit.ViaHelper', 'U=<UserId>');
        Observer.Expect('edit.FromSetup', 'Column 1');
        Observer.Expect('edit.Area3', 'U=<UserId>');
        Observer.Expect('edit.Plain', 'U=<UserId>');
        Observer.Expect('edit.Literal', 'Lit');
        Observer.Expect('edit.OnPage', 'U=<UserId>');
        Observer.Expect('afterOpen.Direct', 'U=<UserId>');
        Observer.Expect('new.Direct', 'U=<UserId>');
        Observer.Expect('new.Upper', 'U=<UserId>');
        Observer.Expect('new.ViaHelper', 'U=<UserId>');
        Observer.Expect('new.FromSetup', 'Column 1');
        Observer.Expect('new.Area3', 'U=<UserId>');
        Observer.Expect('new.Plain', 'U=<UserId>');
        Observer.Expect('new.Literal', 'Lit');
        Observer.Expect('new.OnPage', 'U=<UserId>');
        Observer.Verify();
    end;

    [Test]
    procedure UY_Card_Setup()
    var
        Card: TestPage "LT UY Card";
    begin
        CleanUp();
        SeedSetup();
        SeedLine(1);
        Card.OpenView();
        CardCaptions('view', Card);
        Card.Close();
        Card.OpenNew();
        CardCaptions('new', Card);
        Observer.Expect('view.Direct', 'U=<UserId>');
        Observer.Expect('view.Upper', 'U=<UserId>');
        Observer.Expect('view.ViaHelper', 'U=<UserId>');
        Observer.Expect('view.FromSetup', 'Colour 1');
        Observer.Expect('view.Area3', 'U=<UserId>');
        Observer.Expect('view.Plain', 'U=<UserId>');
        Observer.Expect('view.Literal', 'Lit');
        Observer.Expect('view.OnPage', 'U=<UserId>');
        Observer.Expect('new.Direct', 'U=<UserId>');
        Observer.Expect('new.Upper', 'U=<UserId>');
        Observer.Expect('new.ViaHelper', 'U=<UserId>');
        Observer.Expect('new.FromSetup', 'Colour 1');
        Observer.Expect('new.Area3', 'U=<UserId>');
        Observer.Expect('new.Plain', 'U=<UserId>');
        Observer.Expect('new.Literal', 'Lit');
        Observer.Expect('new.OnPage', 'U=<UserId>');
        Observer.Verify();
    end;

    [Test]
    procedure UY_Card_NoRows()
    var
        Card: TestPage "LT UY Card";
    begin
        CleanUp();
        SeedSetup();
        Card.OpenView();
        CardCaptions('view', Card);
        Observer.Expect('view.Direct', 'U=<UserId>');
        Observer.Expect('view.Upper', 'U=<UserId>');
        Observer.Expect('view.ViaHelper', 'U=<UserId>');
        Observer.Expect('view.FromSetup', 'Colour 1');
        Observer.Expect('view.Area3', 'U=<UserId>');
        Observer.Expect('view.Plain', 'U=<UserId>');
        Observer.Expect('view.Literal', 'Lit');
        Observer.Expect('view.OnPage', 'U=<UserId>');
        Observer.Verify();
    end;

    [Test]
    procedure UY_List_NoSetup()
    var
        List: TestPage "LT UY List";
    begin
        CleanUp();
        SeedLine(1);
        SeedLine(2);
        List.OpenView();
        ListCaptions('view', List);
        List.Close();
        List.OpenEdit();
        ListCaptions('edit', List);
        List.Close();
        List.OpenNew();
        ListCaptions('new', List);
        Observer.Expect('view.Direct', 'U=<UserId>');
        Observer.Expect('view.Upper', 'U=<UserId>');
        Observer.Expect('view.ViaHelper', 'U=<UserId>');
        Observer.Expect('view.FromSetup', 'Column 1');
        Observer.Expect('view.Area3', 'U=<UserId>');
        Observer.Expect('view.Plain', 'U=<UserId>');
        Observer.Expect('view.Literal', 'Lit');
        Observer.Expect('view.OnPage', 'U=<UserId>');
        Observer.Expect('edit.Direct', 'U=<UserId>');
        Observer.Expect('edit.Upper', 'U=<UserId>');
        Observer.Expect('edit.ViaHelper', 'U=<UserId>');
        Observer.Expect('edit.FromSetup', 'Column 1');
        Observer.Expect('edit.Area3', 'U=<UserId>');
        Observer.Expect('edit.Plain', 'U=<UserId>');
        Observer.Expect('edit.Literal', 'Lit');
        Observer.Expect('edit.OnPage', 'U=<UserId>');
        Observer.Expect('new.Direct', 'U=<UserId>');
        Observer.Expect('new.Upper', 'U=<UserId>');
        Observer.Expect('new.ViaHelper', 'U=<UserId>');
        Observer.Expect('new.FromSetup', 'Column 1');
        Observer.Expect('new.Area3', 'U=<UserId>');
        Observer.Expect('new.Plain', 'U=<UserId>');
        Observer.Expect('new.Literal', 'Lit');
        Observer.Expect('new.OnPage', 'U=<UserId>');
        Observer.Verify();
    end;

    [Test]
    procedure UY_List_Setup()
    var
        List: TestPage "LT UY List";
    begin
        CleanUp();
        SeedSetup();
        SeedLine(1);
        SeedLine(2);
        List.OpenView();
        ListCaptions('view', List);
        List.GoToKey(2);
        ListCaptions('row2', List);
        Observer.Expect('view.Direct', 'U=<UserId>');
        Observer.Expect('view.Upper', 'U=<UserId>');
        Observer.Expect('view.ViaHelper', 'U=<UserId>');
        Observer.Expect('view.FromSetup', 'Colour 1');
        Observer.Expect('view.Area3', 'U=<UserId>');
        Observer.Expect('view.Plain', 'U=<UserId>');
        Observer.Expect('view.Literal', 'Lit');
        Observer.Expect('view.OnPage', 'U=<UserId>');
        Observer.Expect('row2.Direct', 'U=<UserId>');
        Observer.Expect('row2.Upper', 'U=<UserId>');
        Observer.Expect('row2.ViaHelper', 'U=<UserId>');
        Observer.Expect('row2.FromSetup', 'Colour 1');
        Observer.Expect('row2.Area3', 'U=<UserId>');
        Observer.Expect('row2.Plain', 'U=<UserId>');
        Observer.Expect('row2.Literal', 'Lit');
        Observer.Expect('row2.OnPage', 'U=<UserId>');
        Observer.Verify();
    end;

    [Test]
    procedure UY_List_NoRows()
    var
        List: TestPage "LT UY List";
    begin
        CleanUp();
        SeedSetup();
        List.OpenView();
        ListCaptions('view', List);
        Observer.Expect('view.Direct', 'U=<UserId>');
        Observer.Expect('view.Upper', 'U=<UserId>');
        Observer.Expect('view.ViaHelper', 'U=<UserId>');
        Observer.Expect('view.FromSetup', 'Colour 1');
        Observer.Expect('view.Area3', 'U=<UserId>');
        Observer.Expect('view.Plain', 'U=<UserId>');
        Observer.Expect('view.Literal', 'Lit');
        Observer.Expect('view.OnPage', 'U=<UserId>');
        Observer.Verify();
    end;

    [Test]
    procedure UY_Card_SetupChangedWhileOpen()
    var
        Card: TestPage "LT UY Card";
        Setup: Record "LT UY Setup";
    begin
        CleanUp();
        SeedSetup();
        SeedLine(1);
        Card.OpenView();
        Observer.Observe('open', Shape(Card.FromSetup.Caption()));
        Setup.Get(UpperCase(UserId()));
        Setup."Column Caption" := 'Changed';
        Setup.Modify();
        Observer.Observe('changed', Shape(Card.FromSetup.Caption()));
        Card.Close();
        Card.OpenView();
        Observer.Observe('reopened', Shape(Card.FromSetup.Caption()));
        Observer.Expect('open', 'Colour 1');
        Observer.Expect('changed', 'Colour 1');
        Observer.Expect('reopened', 'Changed 1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalListHandler')]
    procedure UY_ModalList()
    var
        Line: Record "LT UY Line";
    begin
        CleanUp();
        SeedSetup();
        SeedLine(1);
        Line.FindFirst();
        Page.RunModal(Page::"LT UY List", Line);
        Observer.Expect('modal.Direct', 'U=<UserId>');
        Observer.Expect('modal.Upper', 'U=<UserId>');
        Observer.Expect('modal.ViaHelper', 'U=<UserId>');
        Observer.Expect('modal.FromSetup', 'Colour 1');
        Observer.Expect('modal.Area3', 'U=<UserId>');
        Observer.Expect('modal.Plain', 'U=<UserId>');
        Observer.Expect('modal.Literal', 'Lit');
        Observer.Expect('modal.OnPage', 'U=<UserId>');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ModalListHandler(var List: TestPage "LT UY List")
    begin
        ListCaptions('modal', List);
    end;
}

codeunit 89870 "LT UY CaptionClass Counts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT UY Log";
        Observer: Codeunit "Probe Observer";

    local procedure CleanUp()
    var
        Counted: Record "LT UY Counted";
    begin
        Counted.DeleteAll();
    end;

    local procedure Seed()
    var
        Counted: Record "LT UY Counted";
    begin
        Counted.Id := 1;
        Counted.Insert();
        Counted.Id := 2;
        Counted.Insert();
    end;

    [Test]
    procedure UY_Counts_Card()
    var
        Card: TestPage "LT UY Counted Card";
        Round: Integer;
        Got: Text;
    begin
        CleanUp();
        Seed();
        for Round := 1 to 2 do begin
            Log.Start(UserId());
            Card.OpenView();
            Got += 'open ' + Log.Take();
            Observer.Observe('caption' + Format(Round), Card.Counted.Caption().Replace(UserId(), '<UserId>'));
            Card.Close();
            Got += ' close ' + Log.Take() + '|';
        end;
        Observer.Observe('cycles', Got);
        Observer.Expect('caption1', 'U=<UserId>');
        Observer.Expect('caption2', 'U=<UserId>');
        Observer.Expect('cycles', 'open empty=8 rows=1 otheruser=0 close empty=0 rows=0 otheruser=0|open empty=8 rows=1 otheruser=0 close empty=0 rows=0 otheruser=0|');
        Observer.Verify();
    end;

    [Test]
    procedure UY_Counts_List()
    var
        List: TestPage "LT UY Counted List";
        Round: Integer;
        Got: Text;
    begin
        CleanUp();
        Seed();
        for Round := 1 to 2 do begin
            Log.Start(UserId());
            List.OpenView();
            Got += 'open ' + Log.Take();
            Observer.Observe('caption' + Format(Round), List.Counted.Caption().Replace(UserId(), '<UserId>'));
            List.Close();
            Got += ' close ' + Log.Take() + '|';
        end;
        Observer.Observe('cycles', Got);
        Observer.Expect('caption1', 'U=<UserId>');
        Observer.Expect('caption2', 'U=<UserId>');
        Observer.Expect('cycles', 'open empty=7 rows=1 otheruser=0 close empty=0 rows=0 otheruser=0|open empty=7 rows=1 otheruser=0 close empty=0 rows=0 otheruser=0|');
        Observer.Verify();
    end;

    [Test]
    procedure UY_Counts_Record()
    var
        Counted: Record "LT UY Counted";
        Ref: RecordRef;
        Got: Text;
    begin
        CleanUp();
        Seed();
        Log.Start(UserId());
        Observer.Observe('fieldcaption', Counted.FieldCaption(Counted).Replace(UserId(), '<UserId>'));
        Got := 'empty ' + Log.Take();
        Counted.Get(1);
        Observer.Observe('fieldcaptionRow', Counted.FieldCaption(Counted).Replace(UserId(), '<UserId>'));
        Got += ' row ' + Log.Take();
        Ref.Open(Database::"LT UY Counted");
        Observer.Observe('fieldref', Ref.Field(2).Caption().Replace(UserId(), '<UserId>'));
        Got += ' ref ' + Log.Take();
        Observer.Observe('runs', Got);
        Observer.Expect('fieldcaption', 'U=<UserId>');
        Observer.Expect('fieldcaptionRow', 'U=<UserId>');
        Observer.Expect('fieldref', 'U=<UserId>');
        Observer.Expect('runs', 'empty empty=1 rows=0 otheruser=0 row empty=0 rows=1 otheruser=0 ref empty=1 rows=0 otheruser=0');
        Observer.Verify();
    end;
}
