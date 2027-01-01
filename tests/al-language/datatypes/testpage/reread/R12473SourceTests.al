// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own log, table and pages below
// Probe: al-runner issue 12427: a Card whose current row is only in memory (filled in OnOpenPage or in OnFindRecord), with
//   and without OnFindRecord returning true, then the built-in View or Edit action; also on an empty table. The open of a
//   StandardDialog with a source table.
//   Each test asserts one string: the triggers, the page state and the values before and after the action.
// Result: with OnFindRecord the card keeps the row and stays open. Without it the stored row 20000 replaces the fill.
// Measured on BC 28.5.
// Not measured: View and Edit on a StandardDialog (View ends in a NullReferenceException inside BC); NavigatePage,
//   ConfirmationDialog and other page types.
// BC versions: 27, 28, 29

codeunit 99979 "RVQ Source Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Line: Text)
    begin
        if Entries <> '' then
            Entries += ' ';
        Entries += Line;
    end;

    procedure Take() R: Text
    begin
        R := '[' + Entries + ']';
        Entries := '';
    end;
}

table 99868 "RVQ D"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Line No."; Integer) { } field(2; Description; Text[30]) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }
}

page 99825 "RVQ D Card Find"
{
    PageType = Card;
    SourceTable = "RVQ D";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }

    var
        Log: Codeunit "RVQ Source Log";

    trigger OnOpenPage()
    begin
        Log.Add('open');
        Rec.Init();
        Rec."Line No." := 90000;
        Rec.Description := 'mem';
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('find(' + Which + ')');
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ',' + Rec.Description + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;
}

page 99907 "RVQ D Card NoFind"
{
    PageType = Card;
    SourceTable = "RVQ D";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }

    var
        Log: Codeunit "RVQ Source Log";

    trigger OnOpenPage()
    begin
        Log.Add('open');
        Rec.Init();
        Rec."Line No." := 90000;
        Rec.Description := 'mem';
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ',' + Rec.Description + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;
}

page 99908 "RVQ D Card FindFill"
{
    PageType = Card;
    SourceTable = "RVQ D";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }

    var
        Log: Codeunit "RVQ Source Log";

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('find(' + Which + ')');
        Rec.Init();
        Rec."Line No." := 90000;
        Rec.Description := 'mem';
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ',' + Rec.Description + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;
}

page 99909 "RVQ D Dialog Find"
{
    PageType = StandardDialog;
    SourceTable = "RVQ D";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }

    var
        Log: Codeunit "RVQ Source Log";

    trigger OnOpenPage()
    begin
        Log.Add('open');
        Rec.Init();
        Rec."Line No." := 90000;
        Rec.Description := 'mem';
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.Add('find(' + Which + ')');
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr(' + Format(Rec."Line No.") + ',' + Rec.Description + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr(' + Format(Rec."Line No.") + ')');
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;
}

page 99910 "RVQ F Dialog Plain"
{
    PageType = StandardDialog;
    SourceTable = "RVQ D";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("Line No."; Rec."Line No.") { } field(Description; Rec.Description) { } } }
}

codeunit 99976 "RVQ Source Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RVQ Source Log";

    local procedure Init(Empty: Boolean)
    var
        D: Record "RVQ D";
    begin
        D.DeleteAll();
        if not Empty then begin
            D."Line No." := 10000;
            D.Description := 'a';
            D.Insert();
            D."Line No." := 20000;
            D.Description := 'b';
            D.Insert();
        end;
        Log.Take();
    end;

    local procedure Mode(Kind: Integer; FromView: Boolean; Empty: Boolean) R: Text
    var
        CF: TestPage "RVQ D Card Find";
        CN: TestPage "RVQ D Card NoFind";
        CL: TestPage "RVQ D Card FindFill";
        S: Text;
    begin
        Init(Empty);
        case Kind of
            1:
                if FromView then
                    CF.OpenView()
                else
                    CF.OpenEdit();
            2:
                if FromView then
                    CN.OpenView()
                else
                    CN.OpenEdit();
            3:
                if FromView then
                    CL.OpenView()
                else
                    CL.OpenEdit();
        end;
        R := 'open=' + Log.Take();
        Read(Kind, CF, CN, CL, S);
        R += ' ' + S + ' read=' + Log.Take();
        case Kind of
            1:
                if FromView then
                    CF.Edit().Invoke()
                else
                    CF.View().Invoke();
            2:
                if FromView then
                    CN.Edit().Invoke()
                else
                    CN.View().Invoke();
            3:
                if FromView then
                    CL.Edit().Invoke()
                else
                    CL.View().Invoke();
        end;
        R += ' act=' + Log.Take();
        if Read(Kind, CF, CN, CL, S) then
            R += ' ' + S
        else
            R += ' ERR(' + GetLastErrorText() + ')';
        R += ' read2=' + Log.Take();
    end;

    [TryFunction]
    local procedure Read(Kind: Integer; var CF: TestPage "RVQ D Card Find"; var CN: TestPage "RVQ D Card NoFind"; var CL: TestPage "RVQ D Card FindFill"; var S: Text)
    begin
        case Kind of
            1:
                S := 'ed=' + Format(CF.Editable()) + ' no=' + CF."Line No.".Value + ' d=' + CF.Description.Value;
            2:
                S := 'ed=' + Format(CN.Editable()) + ' no=' + CN."Line No.".Value + ' d=' + CN.Description.Value;
            3:
                S := 'ed=' + Format(CL.Editable()) + ' no=' + CL."Line No.".Value + ' d=' + CL.Description.Value;
        end;
    end;

    [Test]
    procedure D_CardFind_View()
    begin
        Assert.AreEqual('open=[open find(=><) agr(90000,mem) agcr(90000)] ed=Yes no=90000 d=mem read=[] act=[find(=) agr(90000,mem) agcr(90000)] ed=No no=90000 d=mem read2=[]', Mode(1, false, false), 'D_CardFind_View');
    end;

    [Test]
    procedure D_CardFind_Edit()
    begin
        Assert.AreEqual('open=[open find(=><) agr(90000,mem) agcr(90000)] ed=No no=90000 d=mem read=[] act=[find(=) agr(90000,mem) agcr(90000)] ed=Yes no=90000 d=mem read2=[]', Mode(1, true, false), 'D_CardFind_Edit');
    end;

    [Test]
    procedure D_CardFind_View_Empty()
    begin
        Assert.AreEqual('open=[open find(=><) agr(90000,mem) agcr(90000)] ed=Yes no=90000 d=mem read=[] act=[find(=) agr(90000,mem) agcr(90000)] ed=No no=90000 d=mem read2=[]', Mode(1, false, true), 'D_CardFind_View_Empty');
    end;

    [Test]
    procedure D_CardNoFind_View()
    begin
        Assert.AreEqual('open=[open agr(20000,b) agcr(20000)] ed=Yes no=20000 d=b read=[] act=[agr(20000,b) agcr(20000)] ed=No no=20000 d=b read2=[]', Mode(2, false, false), 'D_CardNoFind_View');
    end;

    [Test]
    procedure D_CardNoFind_Edit()
    begin
        Assert.AreEqual('open=[open agr(20000,b) agcr(20000)] ed=No no=20000 d=b read=[] act=[agr(20000,b) agcr(20000)] ed=Yes no=20000 d=b read2=[]', Mode(2, true, false), 'D_CardNoFind_Edit');
    end;

    [Test]
    procedure D_CardNoFind_View_Empty()
    begin
        Assert.AreEqual('open=[open agcr(0)] ed=Yes no= d= read=[] act=[] ed=No no= d= read2=[]', Mode(2, false, true), 'D_CardNoFind_View_Empty');
    end;

    [Test]
    procedure D_CardFindFill_View()
    begin
        Assert.AreEqual('open=[find(=><) agr(90000,mem) agcr(90000)] ed=Yes no=90000 d=mem read=[] act=[find(=) agr(90000,mem) agcr(90000)] ed=No no=90000 d=mem read2=[]', Mode(3, false, false), 'D_CardFindFill_View');
    end;

    [Test]
    procedure D_CardFindFill_Edit()
    begin
        Assert.AreEqual('open=[find(=><) agr(90000,mem) agcr(90000)] ed=No no=90000 d=mem read=[] act=[find(=) agr(90000,mem) agcr(90000)] ed=Yes no=90000 d=mem read2=[]', Mode(3, true, false), 'D_CardFindFill_Edit');
    end;

    local procedure InitOneRow()
    var
        D: Record "RVQ D";
    begin
        D.DeleteAll();
        D."Line No." := 10000;
        D.Description := 'a';
        D.Insert();
        Log.Take();
    end;

    [Test]
    procedure F1_DialogPlain_Open()
    var
        P: TestPage "RVQ F Dialog Plain";
        R: Text;
    begin
        InitOneRow();
        P.OpenEdit();
        R := StrSubstNo('opened ed=%1 no=%2 d=%3', P.Editable(), P."Line No.".Value, P.Description.Value);
        Assert.AreEqual('opened ed=Yes no=10000 d=a', R, 'F1_DialogPlain_Open');
    end;

    [Test]
    procedure F3_DialogFind_Open()
    var
        P: TestPage "RVQ D Dialog Find";
        R: Text;
    begin
        InitOneRow();
        P.OpenEdit();
        R := StrSubstNo('opened %1 no=%2 d=%3', Log.Take(), P."Line No.".Value, P.Description.Value);
        Assert.AreEqual('opened [open find(=><) agr(90000,mem) agcr(90000)] no=90000 d=mem', R, 'F3_DialogFind_Open');
    end;
}
