// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// local object: the triggers and properties of a ListPart and of its host Document are what is under test
// Fixtures used: Assert; own tables, pages, page extensions and codeunits 78100 to 78266 (the file XRecPartTriggerPairs.al uses the tables, the log and the helper)
// Pins (al-runner PR 12290) which page triggers run, with which xRec, when a test page moves to a row of a part and then
//   sets a field whose OnValidate calls CurrPage.Update(true).
// BC versions: 27, 28, 29. Measured on 28.5 only.
// Log words: the tag, the row's line, '<', xRec's line and ':' xRec's three quantities. Tags: i OnInit, o OnOpenPage,
//   g OnAfterGetRecord, c OnAfterGetCurrRecord, a the page extension's OnAfterValidate, f OnFindRecord with Which,
//   F, N, X the host's OnFindRecord, OnNextRecord and OnAfterGetCurrRecord. After '=': the stored rows, line:quantities.

table 78100 "PXS Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Qty; Integer) { }
        field(4; Qty2; Integer) { }
        field(5; Qty3; Integer) { }
    }
    keys { key(PK; "Doc No.", "Line No.") { Clustered = true; } }
}

table 78241 "PXS Head"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

// singleinstance-shared-on-purpose: both test codeunits of this pair of files use this log; every test starts with "PXS Helper".Seed, which empties it
codeunit 78102 "PXS Log"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Add(Tag: Text)
    begin
        Log += Tag + ' ';
    end;

    // tag, the row's line, then xRec's line and quantities
    procedure T(Tag: Text; R: Record "PXS Line"; X: Record "PXS Line")
    begin
        Add(Tag + Format(R."Line No." div 1000) + '<' + Format(X."Line No." div 1000) + ':' + Format(X.Qty) + Format(X.Qty2) + Format(X.Qty3));
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Log;
        Log := '';
        exit(Result);
    end;
}

codeunit 78105 "PXS Helper"
{
    var
        Log: Codeunit "PXS Log";
        Steps: Dictionary of [Text, Text];

    procedure Seed(Count: Integer)
    var
        Head: Record "PXS Head";
        Line: Record "PXS Line";
        No: Integer;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        for No := 1 to Count do begin
            Line."Doc No." := 'H1';
            Line."Line No." := No * 10000;
            Line.Qty := No;
            Line.Qty2 := No;
            Line.Qty3 := No;
            Line.Insert();
        end;
        Log.Take();
        Clear(Steps);
    end;

    // Ends a step: keeps the log written since the last step and the stored rows.
    procedure Note(StepName: Text)
    var
        Line: Record "PXS Line";
        Trace: Text;
    begin
        Trace := Log.Take() + '= ';
        if Line.FindSet() then
            repeat
                Trace += Format(Line."Line No." div 1000) + ':' + Format(Line.Qty) + Format(Line.Qty2) + Format(Line.Qty3) + ' ';
            until Line.Next() = 0;
        Steps.Set(StepName, Trace.TrimEnd());
    end;

    procedure Step(StepName: Text): Text
    begin
        exit(Steps.Get(StepName));
    end;
}

// OnFindRecord's Which after CurrPage.Update(true). RA: the measured part. RB: without OnAfterGetCurrRecord.
// RC: without DelayedInsert. RD: RefreshOnActivate on the part. RE: a marked view.
page 78200 "PXS RA"
{
    PageType = ListPart;
    SourceTable = "PXS Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }

    var
        Log: Codeunit "PXS Log";

    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
}

page 78201 "PXS RB"
{
    PageType = ListPart;
    SourceTable = "PXS Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }

    var
        Log: Codeunit "PXS Log";

    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
}

page 78259 "PXS RC"
{
    PageType = ListPart;
    SourceTable = "PXS Line";
    AutoSplitKey = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }

    var
        Log: Codeunit "PXS Log";

    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
}

page 78203 "PXS RD"
{
    PageType = ListPart;
    SourceTable = "PXS Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    RefreshOnActivate = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }

    var
        Log: Codeunit "PXS Log";

    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
}

page 78260 "PXS RE"
{
    PageType = ListPart;
    SourceTable = "PXS Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }

    var
        Log: Codeunit "PXS Log";

    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage()
    var
        Line: Record "PXS Line";
    begin
        Log.Add('o');
        if Line.FindSet() then
            repeat
                Rec.Get(Line."Doc No.", Line."Line No.");
                Rec.Mark(true);
            until Line.Next() = 0;
        Rec.MarkedOnly(true);
    end;

    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
}

pageextension 78210 "PXS RA E" extends "PXS RA" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78211 "PXS RB E" extends "PXS RB" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78212 "PXS RC E" extends "PXS RC" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78213 "PXS RD E" extends "PXS RD" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78214 "PXS RE E" extends "PXS RE" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }

page 78261 "PXS V0"
{
    PageType = Document;
    SourceTable = "PXS Head";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS RA") { SubPageLink = "Doc No." = field("No."); } } }
}

page 78262 "PXS VB"
{
    PageType = Document;
    SourceTable = "PXS Head";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS RB") { SubPageLink = "Doc No." = field("No."); } } }
}

page 78263 "PXS VC"
{
    PageType = Document;
    SourceTable = "PXS Head";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS RC") { SubPageLink = "Doc No." = field("No."); } } }
}

page 78264 "PXS VD"
{
    PageType = Document;
    SourceTable = "PXS Head";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS RD") { SubPageLink = "Doc No." = field("No."); } } }
}

page 78265 "PXS VE"
{
    PageType = Document;
    SourceTable = "PXS Head";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS RE") { SubPageLink = "Doc No." = field("No."); } } }
}

page 78266 "PXS VF"
{
    PageType = Document;
    SourceTable = "PXS Head";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS RA") { SubPageLink = "Doc No." = field("No."); } } }

    var
        Log: Codeunit "PXS Log";

    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('F' + Which); exit(Rec.Find(Which)); end;
}

page 78226 "PXS VN"
{
    PageType = Document;
    SourceTable = "PXS Head";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS RA") { SubPageLink = "Doc No." = field("No."); } } }

    var
        Log: Codeunit "PXS Log";

    trigger OnNextRecord(Steps: Integer): Integer begin Log.Add('N' + Format(Steps)); exit(Rec.Next(Steps)); end;
}

page 78227 "PXS VX"
{
    PageType = Document;
    SourceTable = "PXS Head";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS RA") { SubPageLink = "Doc No." = field("No."); } } }
}

pageextension 78228 "PXS VX E" extends "PXS VX"
{
    var
        Log: Codeunit "PXS Log";

    trigger OnAfterGetCurrRecord() begin Log.Add('X'); end;
}

page 78229 "PXS VR"
{
    PageType = Document;
    SourceTable = "PXS Head";
    RefreshOnActivate = true;
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS RA") { SubPageLink = "Doc No." = field("No."); } } }
}

page 78230 "PXS VS"
{
    PageType = Document;
    SourceTable = "PXS Head";
    ApplicationArea = All;
    UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS RA") { SubPageLink = "Doc No." = field("No."); SubPageView = where(Qty3 = filter(<> 99)); } } }
}

// V0: document and part RA. VB: part without OnAfterGetCurrRecord. VC: part without DelayedInsert. VD: RefreshOnActivate on
// the part. VE: marked view. VF, VN, VX: host OnFindRecord, OnNextRecord, extension OnAfterGetCurrRecord. VR:
// RefreshOnActivate on the host. VS: SubPageView filter.
// First2, Last2, Last3, Last5: the first or the last of 2, 3 or 5 stored lines. New2, New3, New5: a new line below them.
// _Move asserts the calls of opening and moving to the row. _SetValue asserts the calls of Qty2.SetValue and of Close.
codeunit 78240 "PXS Reread Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        H: Codeunit "PXS Helper";
        A0: Label 'i o f=>< g10<0:000 g20<10:111 g10<20:222 f= g10<10:111 c10<0:000 = 10:111 20:222', Locked = true;
        S1: Label 'a10<10:111 f=> g10<10:111 g20<10:171 g10<20:222 f= g10<10:171 c10<10:171 = 10:171 20:222', Locked = true;
        C2: Label '= 10:171 20:222', Locked = true;
        A3: Label 'i o f=>< g10<0:000 g20<10:111 g10<20:222 f= g10<10:111 c10<0:000 c0<0:000 g20<0:000 f= g20<20:222 c20<10:111 = 10:111 20:222', Locked = true;
        S4: Label 'a20<20:222 f=> g20<20:222 g10<20:272 g20<10:111 f= g20<20:272 c20<20:272 = 10:111 20:272', Locked = true;
        C5: Label '= 10:111 20:272', Locked = true;
        A6: Label 'i o f=>< g10<0:000 g20<10:111 g10<20:222 f= g10<10:111 c10<0:000 c0<0:000 g20<0:000 f= g20<20:222 c20<10:111 c0<0:000 = 10:111 20:222', Locked = true;
        S7: Label 'a30<0:000 f=> g30<0:000 g20<30:070 g10<20:222 g30<10:111 f= g30<30:070 c30<30:070 = 10:111 20:222 30:070', Locked = true;
        C8: Label '= 10:111 20:222 30:070', Locked = true;
        A9: Label 'i o f=>< g10<0:000 g20<10:111 g30<20:222 g10<30:333 f= g10<10:111 c10<0:000 c0<0:000 g30<0:000 f= g30<30:333 c30<10:111 = 10:111 20:222 30:333', Locked = true;
        S10: Label 'a30<30:333 f=> g30<30:333 g20<30:373 g10<20:222 g30<10:111 f= g30<30:373 c30<30:373 = 10:111 20:222 30:373', Locked = true;
        C11: Label '= 10:111 20:222 30:373', Locked = true;
        A12: Label 'i o f=>< g10<0:000 g20<10:111 g30<20:222 g10<30:333 f= g10<10:111 c10<0:000 c0<0:000 g30<0:000 f= g30<30:333 c30<10:111 c0<0:000 = 10:111 20:222 30:333', Locked = true;
        S13: Label 'a40<0:000 f=> g40<0:000 g30<40:070 g20<30:333 g10<20:222 g40<10:111 f= g40<40:070 c40<40:070 = 10:111 20:222 30:333 40:070', Locked = true;
        C14: Label '= 10:111 20:222 30:333 40:070', Locked = true;
        A15: Label 'i o f=>< g10<0:000 g20<10:111 g30<20:222 g40<30:333 g50<40:444 g10<50:555 f= g10<10:111 c10<0:000 c0<0:000 g50<0:000 f= g50<50:555 c50<10:111 = 10:111 20:222 30:333 40:444 50:555', Locked = true;
        S16: Label 'a50<50:555 f=> g50<50:555 g40<50:575 g30<40:444 g20<30:333 g10<20:222 g50<10:111 f= g50<50:575 c50<50:575 = 10:111 20:222 30:333 40:444 50:575', Locked = true;
        C17: Label '= 10:111 20:222 30:333 40:444 50:575', Locked = true;
        A18: Label 'i o f=>< g10<0:000 g20<10:111 g30<20:222 g40<30:333 g50<40:444 g10<50:555 f= g10<10:111 c10<0:000 c0<0:000 g50<0:000 f= g50<50:555 c50<10:111 c0<0:000 = 10:111 20:222 30:333 40:444 50:555', Locked = true;
        S19: Label 'a60<0:000 f=> g60<0:000 g50<60:070 g40<50:555 g30<40:444 g20<30:333 g10<20:222 g60<10:111 f= g60<60:070 c60<60:070 = 10:111 20:222 30:333 40:444 50:555 60:070', Locked = true;
        C20: Label '= 10:111 20:222 30:333 40:444 50:555 60:070', Locked = true;
        A21: Label 'i o f=>< g10<0:000 g20<10:111 g10<20:222 = 10:111 20:222', Locked = true;
        S22: Label 'a10<10:111 f=> g10<10:111 g20<10:171 g10<20:222 = 10:171 20:222', Locked = true;
        S23: Label 'g20<0:000 a20<20:222 f=> g20<20:222 g10<20:272 = 10:111 20:272', Locked = true;
        C24: Label 'g20<10:111 = 10:111 20:272', Locked = true;
        S25: Label 'a30<0:000 f=> g30<0:000 g20<30:070 g10<20:222 = 10:111 20:222 30:070', Locked = true;
        C26: Label 'g30<10:111 = 10:111 20:222 30:070', Locked = true;
        A27: Label 'i o f=>< g10<0:000 g20<10:111 g30<20:222 g10<30:333 = 10:111 20:222 30:333', Locked = true;
        S28: Label 'g30<0:000 a30<30:333 f=> g30<30:333 g20<30:373 g10<20:222 = 10:111 20:222 30:373', Locked = true;
        C29: Label 'g30<10:111 = 10:111 20:222 30:373', Locked = true;
        S30: Label 'a40<0:000 f=> g40<0:000 g30<40:070 g20<30:333 g10<20:222 = 10:111 20:222 30:333 40:070', Locked = true;
        C31: Label 'g40<10:111 = 10:111 20:222 30:333 40:070', Locked = true;
        A32: Label 'i o f=>< g10<0:000 g20<10:111 g30<20:222 g40<30:333 g50<40:444 g10<50:555 = 10:111 20:222 30:333 40:444 50:555', Locked = true;
        S33: Label 'g50<0:000 a50<50:555 f=> g50<50:555 g40<50:575 g30<40:444 g20<30:333 g10<20:222 = 10:111 20:222 30:333 40:444 50:575', Locked = true;
        C34: Label 'g50<10:111 = 10:111 20:222 30:333 40:444 50:575', Locked = true;
        S35: Label 'a60<0:000 f=> g60<0:000 g50<60:070 g40<50:555 g30<40:444 g20<30:333 g10<20:222 = 10:111 20:222 30:333 40:444 50:555 60:070', Locked = true;
        C36: Label 'g60<10:111 = 10:111 20:222 30:333 40:444 50:555 60:070', Locked = true;
        A37: Label 'i o f=> g20<0:000 g10<20:222 g20<10:111 f= g20<20:222 c20<0:000 g10<20:222 f= g10<10:111 c10<20:222 = 10:111 20:222', Locked = true;
        A38: Label 'i o f=> g20<0:000 g10<20:222 g20<10:111 f= g20<20:222 c20<0:000 c0<0:000 g20<0:000 f= g20<20:222 c20<20:222 = 10:111 20:222', Locked = true;
        A39: Label 'i o f=> g20<0:000 g10<20:222 g20<10:111 f= g20<20:222 c20<0:000 c0<0:000 g20<0:000 f= g20<20:222 c20<20:222 c0<0:000 = 10:111 20:222', Locked = true;
        S40: Label 'a30<0:000 f=> f=>< g20<0:000 g10<20:222 g20<10:111 f= g20<20:222 c20<30:070 = 10:111 20:222 30:070', Locked = true;
        A41: Label 'i o F=>< f=>< g10<0:000 g20<10:111 g10<20:222 f= g10<10:111 c10<0:000 F- = 10:111 20:222', Locked = true;
        A42: Label 'i o F=>< f=>< g10<0:000 g20<10:111 g10<20:222 f= g10<10:111 c10<0:000 F- c0<0:000 g20<0:000 f= g20<20:222 c20<10:111 = 10:111 20:222', Locked = true;
        A43: Label 'i o F=>< f=>< g10<0:000 g20<10:111 g10<20:222 f= g10<10:111 c10<0:000 F- c0<0:000 g20<0:000 f= g20<20:222 c20<10:111 c0<0:000 = 10:111 20:222', Locked = true;
        A44: Label 'i o X f=>< g10<0:000 g20<10:111 g10<20:222 f= g10<10:111 c10<0:000 X = 10:111 20:222', Locked = true;
        A45: Label 'i o X f=>< g10<0:000 g20<10:111 g10<20:222 f= g10<10:111 c10<0:000 X c0<0:000 g20<0:000 f= g20<20:222 c20<10:111 = 10:111 20:222', Locked = true;
        A46: Label 'i o X f=>< g10<0:000 g20<10:111 g10<20:222 f= g10<10:111 c10<0:000 X c0<0:000 g20<0:000 f= g20<20:222 c20<10:111 c0<0:000 = 10:111 20:222', Locked = true;

    local procedure Move(Expected: Text)
    begin
        Assert.AreEqual(Expected, H.Step('at'), 'open and move to the row');
    end;

    local procedure SetValue(ExpectedSet: Text; ExpectedClose: Text)
    begin
        Assert.AreEqual(ExpectedSet, H.Step('set'), 'Qty2.SetValue');
        Assert.AreEqual(ExpectedClose, H.Step('close'), 'Close');
    end;

    // Kind 1: the first stored line; 2: the last stored line; 3: a new line below the last.
    local procedure V0(Count: Integer; Kind: Integer) var Doc: TestPage "PXS V0"; begin H.Seed(Count); Doc.OpenEdit(); Doc.GoToKey('H1');
        if Kind = 1 then Doc.Lines.First() else Doc.Lines.Last(); if Kind = 3 then Doc.Lines.New(); H.Note('at');
        Doc.Lines.Qty2.SetValue(7); H.Note('set'); Doc.Close(); H.Note('close'); end;
    local procedure VB(Count: Integer; Kind: Integer) var Doc: TestPage "PXS VB"; begin H.Seed(Count); Doc.OpenEdit(); Doc.GoToKey('H1');
        if Kind = 1 then Doc.Lines.First() else Doc.Lines.Last(); if Kind = 3 then Doc.Lines.New(); H.Note('at');
        Doc.Lines.Qty2.SetValue(7); H.Note('set'); Doc.Close(); H.Note('close'); end;
    local procedure VC(Kind: Integer) var Doc: TestPage "PXS VC"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1');
        if Kind = 1 then Doc.Lines.First() else Doc.Lines.Last(); if Kind = 3 then Doc.Lines.New(); H.Note('at');
        Doc.Lines.Qty2.SetValue(7); H.Note('set'); Doc.Close(); H.Note('close'); end;
    local procedure VD(Kind: Integer) var Doc: TestPage "PXS VD"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1');
        if Kind = 1 then Doc.Lines.First() else Doc.Lines.Last(); if Kind = 3 then Doc.Lines.New(); H.Note('at');
        Doc.Lines.Qty2.SetValue(7); H.Note('set'); Doc.Close(); H.Note('close'); end;
    local procedure VE(Kind: Integer) var Doc: TestPage "PXS VE"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1');
        if Kind = 1 then Doc.Lines.First() else Doc.Lines.Last(); if Kind = 3 then Doc.Lines.New(); H.Note('at');
        Doc.Lines.Qty2.SetValue(7); H.Note('set'); Doc.Close(); H.Note('close'); end;
    local procedure VF(Kind: Integer) var Doc: TestPage "PXS VF"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1');
        if Kind = 1 then Doc.Lines.First() else Doc.Lines.Last(); if Kind = 3 then Doc.Lines.New(); H.Note('at');
        Doc.Lines.Qty2.SetValue(7); H.Note('set'); Doc.Close(); H.Note('close'); end;
    local procedure VN(Kind: Integer) var Doc: TestPage "PXS VN"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1');
        if Kind = 1 then Doc.Lines.First() else Doc.Lines.Last(); if Kind = 3 then Doc.Lines.New(); H.Note('at');
        Doc.Lines.Qty2.SetValue(7); H.Note('set'); Doc.Close(); H.Note('close'); end;
    local procedure VX(Kind: Integer) var Doc: TestPage "PXS VX"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1');
        if Kind = 1 then Doc.Lines.First() else Doc.Lines.Last(); if Kind = 3 then Doc.Lines.New(); H.Note('at');
        Doc.Lines.Qty2.SetValue(7); H.Note('set'); Doc.Close(); H.Note('close'); end;
    local procedure VR(Kind: Integer) var Doc: TestPage "PXS VR"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1');
        if Kind = 1 then Doc.Lines.First() else Doc.Lines.Last(); if Kind = 3 then Doc.Lines.New(); H.Note('at');
        Doc.Lines.Qty2.SetValue(7); H.Note('set'); Doc.Close(); H.Note('close'); end;
    local procedure VS(Kind: Integer) var Doc: TestPage "PXS VS"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1');
        if Kind = 1 then Doc.Lines.First() else Doc.Lines.Last(); if Kind = 3 then Doc.Lines.New(); H.Note('at');
        Doc.Lines.Qty2.SetValue(7); H.Note('set'); Doc.Close(); H.Note('close'); end;

    [Test] procedure V0_First2_Move() begin V0(2, 1); Move(A0); end;
    [Test] procedure V0_First2_SetValue() begin V0(2, 1); SetValue(S1, C2); end;
    [Test] procedure V0_Last2_Move() begin V0(2, 2); Move(A3); end;
    [Test] procedure V0_Last2_SetValue() begin V0(2, 2); SetValue(S4, C5); end;
    [Test] procedure V0_New2_Move() begin V0(2, 3); Move(A6); end;
    [Test] procedure V0_New2_SetValue() begin V0(2, 3); SetValue(S7, C8); end;
    [Test] procedure V0_Last3_Move() begin V0(3, 2); Move(A9); end;
    [Test] procedure V0_Last3_SetValue() begin V0(3, 2); SetValue(S10, C11); end;
    [Test] procedure V0_New3_Move() begin V0(3, 3); Move(A12); end;
    [Test] procedure V0_New3_SetValue() begin V0(3, 3); SetValue(S13, C14); end;
    [Test] procedure V0_Last5_Move() begin V0(5, 2); Move(A15); end;
    [Test] procedure V0_Last5_SetValue() begin V0(5, 2); SetValue(S16, C17); end;
    [Test] procedure V0_New5_Move() begin V0(5, 3); Move(A18); end;
    [Test] procedure V0_New5_SetValue() begin V0(5, 3); SetValue(S19, C20); end;
    [Test] procedure VB_First2_Move() begin VB(2, 1); Move(A21); end;
    [Test] procedure VB_First2_SetValue() begin VB(2, 1); SetValue(S22, C2); end;
    [Test] procedure VB_Last2_Move() begin VB(2, 2); Move(A21); end;
    [Test] procedure VB_Last2_SetValue() begin VB(2, 2); SetValue(S23, C24); end;
    [Test] procedure VB_New2_Move() begin VB(2, 3); Move(A21); end;
    [Test] procedure VB_New2_SetValue() begin VB(2, 3); SetValue(S25, C26); end;
    [Test] procedure VB_Last3_Move() begin VB(3, 2); Move(A27); end;
    [Test] procedure VB_Last3_SetValue() begin VB(3, 2); SetValue(S28, C29); end;
    [Test] procedure VB_New3_Move() begin VB(3, 3); Move(A27); end;
    [Test] procedure VB_New3_SetValue() begin VB(3, 3); SetValue(S30, C31); end;
    [Test] procedure VB_Last5_Move() begin VB(5, 2); Move(A32); end;
    [Test] procedure VB_Last5_SetValue() begin VB(5, 2); SetValue(S33, C34); end;
    [Test] procedure VB_New5_Move() begin VB(5, 3); Move(A32); end;
    [Test] procedure VB_New5_SetValue() begin VB(5, 3); SetValue(S35, C36); end;
    [Test] procedure VC_First2_Move() begin VC(1); Move(A0); end;
    [Test] procedure VC_First2_SetValue() begin VC(1); SetValue(S1, C2); end;
    [Test] procedure VC_Last2_Move() begin VC(2); Move(A3); end;
    [Test] procedure VC_Last2_SetValue() begin VC(2); SetValue(S4, C5); end;
    [Test] procedure VC_New2_Move() begin VC(3); Move(A6); end;
    [Test] procedure VC_New2_SetValue() begin VC(3); SetValue(S7, C8); end;
    [Test] procedure VD_First2_Move() begin VD(1); Move(A0); end;
    [Test] procedure VD_First2_SetValue() begin VD(1); SetValue(S1, C2); end;
    [Test] procedure VD_Last2_Move() begin VD(2); Move(A3); end;
    [Test] procedure VD_Last2_SetValue() begin VD(2); SetValue(S4, C5); end;
    [Test] procedure VD_New2_Move() begin VD(3); Move(A6); end;
    [Test] procedure VD_New2_SetValue() begin VD(3); SetValue(S7, C8); end;
    [Test] procedure VE_First2_Move() begin VE(1); Move(A37); end;
    [Test] procedure VE_First2_SetValue() begin VE(1); SetValue(S1, C2); end;
    [Test] procedure VE_Last2_Move() begin VE(2); Move(A38); end;
    [Test] procedure VE_Last2_SetValue() begin VE(2); SetValue(S4, C5); end;
    [Test] procedure VE_New2_Move() begin VE(3); Move(A39); end;
    [Test] procedure VE_New2_SetValue() begin VE(3); SetValue(S40, C8); end;
    [Test] procedure VF_First2_Move() begin VF(1); Move(A41); end;
    [Test] procedure VF_First2_SetValue() begin VF(1); SetValue(S1, C2); end;
    [Test] procedure VF_Last2_Move() begin VF(2); Move(A42); end;
    [Test] procedure VF_Last2_SetValue() begin VF(2); SetValue(S4, C5); end;
    [Test] procedure VF_New2_Move() begin VF(3); Move(A43); end;
    [Test] procedure VF_New2_SetValue() begin VF(3); SetValue(S7, C8); end;
    [Test] procedure VN_First2_Move() begin VN(1); Move(A0); end;
    [Test] procedure VN_First2_SetValue() begin VN(1); SetValue(S1, C2); end;
    [Test] procedure VN_Last2_Move() begin VN(2); Move(A3); end;
    [Test] procedure VN_Last2_SetValue() begin VN(2); SetValue(S4, C5); end;
    [Test] procedure VN_New2_Move() begin VN(3); Move(A6); end;
    [Test] procedure VN_New2_SetValue() begin VN(3); SetValue(S7, C8); end;
    [Test] procedure VX_First2_Move() begin VX(1); Move(A44); end;
    [Test] procedure VX_First2_SetValue() begin VX(1); SetValue(S1, C2); end;
    [Test] procedure VX_Last2_Move() begin VX(2); Move(A45); end;
    [Test] procedure VX_Last2_SetValue() begin VX(2); SetValue(S4, C5); end;
    [Test] procedure VX_New2_Move() begin VX(3); Move(A46); end;
    [Test] procedure VX_New2_SetValue() begin VX(3); SetValue(S7, C8); end;
    [Test] procedure VR_First2_Move() begin VR(1); Move(A0); end;
    [Test] procedure VR_First2_SetValue() begin VR(1); SetValue(S1, C2); end;
    [Test] procedure VR_Last2_Move() begin VR(2); Move(A3); end;
    [Test] procedure VR_Last2_SetValue() begin VR(2); SetValue(S4, C5); end;
    [Test] procedure VR_New2_Move() begin VR(3); Move(A6); end;
    [Test] procedure VR_New2_SetValue() begin VR(3); SetValue(S7, C8); end;
    [Test] procedure VS_First2_Move() begin VS(1); Move(A0); end;
    [Test] procedure VS_First2_SetValue() begin VS(1); SetValue(S1, C2); end;
    [Test] procedure VS_Last2_Move() begin VS(2); Move(A3); end;
    [Test] procedure VS_Last2_SetValue() begin VS(2); SetValue(S4, C5); end;
    [Test] procedure VS_New2_Move() begin VS(3); Move(A6); end;
    [Test] procedure VS_New2_SetValue() begin VS(3); SetValue(S7, C8); end;
}
