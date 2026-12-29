// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-designing-parts
// Scope: in-scope. Fixtures of the part-reload R1 matrix.
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001); the LT PRR objects of PartReloadR1Fixtures.al
// Probe: al-runner pull request 11052 review, round 1 (host field validate writes the rows of one ListPart; part of 11038). Host: Card with one ListPart "Lines" linked on
//   the host field "Link No." (heads H1 H2 H3, filter H2|H3 on the host). Rows of H2: B01..Bn, Group Code OLD2, Qty = row number; H1: A01; H3: X01 X02; N1 (no head row): N01 N02.
//   Host fields: Plain (no validate), Cmd and "Cmd Sub" (validate runs the command of "LT PRR Ops": NONE reads, MODALL, MOD:<book>, INS:<book>, DEL:<book>, REN:<book>, DELALL,
//   DELFLT:<filter>, DET, RELINK*, CC:<MODALL|INS|SAME>), page variables PgPlain, PgPartUpd (CurrPage.Lines.Page.Update(false) after), PgUpdBefore / PgUpdAfter (CurrPage.Update(false)).
//   Trace of the part: o OnOpenPage, r<book> OnAfterGetRecord, c<book> OnAfterGetCurrRecord; a long trace is cut to its first four and last four entries plus counts.
//   Steps are numbered; rd = the part's current row (Book/Group Code/Qty), rows = all rows by First/Next. A trailing //0 row is the empty line after the last row.
// local object: the triggers (field OnValidate, part OnAfterGetRecord / OnAfterGetCurrRecord / OnOpenPage) and the part link are what is measured; no shared fixture has them.
// Rule the cells show: a part reloads after a host validate when the validate (1) writes the part's source table by a statement (any company, any row), (2) calls Update
//   (Page.Update on the part or CurrPage.Update; cells S5_*_NoWrite write no line), or (3) changes the link field (cells S6_LinkField_*, no line written). A validate that writes
//   nothing and calls no Update does not reload (S1 Ctl and NoWriteVal). What the reload reads depends on the write kind: see the cells.
// Not measured: ListPlus, Worksheet and Document hosts with one part (pull request 2420 holds Document and ListPlus; pull request 2431 holds Document, ListPlus and Worksheet with two
//   parts), a part page extension, Update(true), Commit in the validate. Shapes that pull request 2420 also holds: Card with one part, ModifyAll, Modify, Insert, Delete of the shown row,
//   relink, with and without a read before. Shapes that pull request 2431 also holds: ModifyAll, Modify, Insert, Delete on the Card host.
// Company: the S10 cells that write through ChangeCompany need a second company in the test database (found by Ops.OtherCompany); they are not valid without one.
// Cleanup: Initialize leaves one row in the other company after the run (nothing else reads table 65041).
// Long logs: a log over 80 characters is cut to its first four and last four entries plus counts (Lg); the middle is not asserted. For the row counts 20 and 60 the middle is the same row sequence.
// BC versions: 27, 28, 29 by CI (the local observation was identical on all three)

table 65040 "LT PRR Head"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Link No."; Code[20]) { }
        field(3; Plain; Code[20]) { }
        field(4; Cmd; Text[50])
        {
            trigger OnValidate()
            var
                Ops: Codeunit "LT PRR Ops";
            begin
                Ops.Run(Rec, Cmd);
            end;
        }
        field(5; "Cmd Sub"; Text[50])
        {
            trigger OnValidate()
            var
                Ops: Codeunit "LT PRR Ops";
            begin
                Ops.Run(Rec, "Cmd Sub");
            end;
        }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}


table 65041 "LT PRR Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; Book; Code[10]) { }
        field(3; "Group Code"; Code[20]) { }
        field(4; Qty; Integer) { }
        field(5; "Det Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT PRR Detail" where("Head No." = field("Head No."), Book = field(Book)));
            Editable = false;
        }
    }
    keys { key(PK; "Head No.", Book) { Clustered = true; } }
}


table 65042 "LT PRR Detail"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; Book; Code[10]) { }
        field(3; Seq; Integer) { }
    }
    keys { key(PK; "Head No.", Book, Seq) { Clustered = true; } }
}


codeunit 65043 "LT PRR Ops"
{
    procedure Run(var Head: Record "LT PRR Head"; Cmd: Text)
    var
        Line: Record "LT PRR Line";
        One: Record "LT PRR Line";
        Other: Record "LT PRR Line";
        Op: Text;
        Arg: Text;
        P: Integer;
        N: Integer;
    begin
        P := StrPos(Cmd, ':');
        if P > 0 then begin
            Op := CopyStr(Cmd, 1, P - 1);
            Arg := CopyStr(Cmd, P + 1);
        end else
            Op := Cmd;
        Line.SetRange("Head No.", Head."No.");
        case Op of
            'NONE':
                N := Line.Count();
            'EXTW', 'SUBW', '':
                ;
            'MODALL':
                Line.ModifyAll("Group Code", 'NEW');
            'MOD':
                begin
                    One.Get(Head."No.", CopyStr(Arg, 1, 10));
                    One."Group Code" := 'NEW';
                    One.Modify();
                end;
            'INS':
                begin
                    One.Init();
                    One."Head No." := Head."No.";
                    One.Book := CopyStr(Arg, 1, 10);
                    One."Group Code" := 'NEW';
                    One.Qty := 99;
                    One.Insert();
                end;
            'DEL':
                begin
                    One.Get(Head."No.", CopyStr(Arg, 1, 10));
                    One.Delete();
                end;
            'REN':
                begin
                    One.Get(Head."No.", CopyStr(Arg, 1, 10));
                    One.Rename(Head."No.", CopyStr(Arg, 1, 9) + 'R');
                end;
            'DELALL':
                Line.DeleteAll();
            'DELFLT':
                begin
                    Line.SetFilter(Book, Arg);
                    Line.DeleteAll();
                end;
            'DET':
                AddDetails(Head."No.");
            'MODALLDET':
                begin
                    Line.ModifyAll("Group Code", 'NEW');
                    AddDetails(Head."No.");
                end;
            'RELINK':
                Head."Link No." := 'H3';
            'RELINKMODNEW':
                begin
                    Other.SetRange("Head No.", 'H3');
                    Other.ModifyAll("Group Code", 'NEW');
                    Head."Link No." := 'H3';
                end;
            'RELINKMODOLD':
                begin
                    Line.ModifyAll("Group Code", 'NEW');
                    Head."Link No." := 'H3';
                end;
            'CC':
                ChangeCo(Head."No.", Arg);
            else
                Error('RR Ops: unknown command %1', Cmd);
        end;
    end;

    local procedure AddDetails(HeadNo: Code[20])
    var
        Line: Record "LT PRR Line";
        Det: Record "LT PRR Detail";
    begin
        Line.SetRange("Head No.", HeadNo);
        if Line.FindSet() then
            repeat
                Det.Init();
                Det."Head No." := Line."Head No.";
                Det.Book := Line.Book;
                Det.Seq := 90;
                Det.Insert();
            until Line.Next() = 0;
    end;

    procedure OtherCompany(): Text
    var
        Co: Record Company;
    begin
        Co.SetFilter(Name, '<>%1', CompanyName());
        if Co.FindFirst() then
            exit(Co.Name);
        exit('');
    end;

    local procedure ChangeCo(HeadNo: Code[20]; Arg: Text)
    var
        Line: Record "LT PRR Line";
        Target: Text;
    begin
        if Arg = 'SAME' then
            Target := CompanyName()
        else
            Target := OtherCompany();
        Line.ChangeCompany(Target);
        Line.SetRange("Head No.", HeadNo);
        if Arg = 'INS' then begin
            Line.Init();
            Line."Head No." := HeadNo;
            Line.Book := 'Z9';
            Line."Group Code" := 'NEW';
            Line.Insert();
        end else
            Line.ModifyAll("Group Code", 'NEW');
    end;
}


codeunit 65044 "LT PRR Sub"
{
    var
        Log: Codeunit "SH Trace";

    [EventSubscriber(ObjectType::Table, Database::"LT PRR Head", 'OnAfterValidateEvent', 'Cmd Sub', false, false)]
    local procedure OnCmdSub(var Rec: Record "LT PRR Head"; var xRec: Record "LT PRR Head"; CurrFieldNo: Integer)
    var
        Line: Record "LT PRR Line";
    begin
        Log.Add('sub');
        if Rec."Cmd Sub" = 'SUBW' then begin
            Line.SetRange("Head No.", Rec."No.");
            Line.ModifyAll("Group Code", 'NEW');
        end;
    end;
}


page 65045 "LT PRR Lines"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRR Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field("Group Code"; Rec."Group Code") { }
                field(Qty; Rec.Qty) { }
            }
        }
    }
    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('o');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('r' + Rec.Book);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('c' + Rec.Book);
    end;
}


page 65046 "LT PRR Lines X"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRR Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field("Group Code"; Rec."Group Code") { }
                field(Qty; Rec.Qty) { }
                field("Det Count"; Rec."Det Count") { }
                field(PV; PgVar) { }
            }
        }
    }
    var
        PgVar: Text;

    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('o');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Rec.CalcFields("Det Count");
        Rec."Group Code" := CopyStr(Rec."Group Code" + '*', 1, 20);
        PgVar := 'pv-' + Rec.Book;
        Log.Add('r' + Rec.Book);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('c' + Rec.Book);
    end;
}


page 65047 "LT PRR Lines Desc"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRR Line";
    SourceTableView = sorting("Head No.", Book) order(descending);
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Book; Rec.Book) { }
                field("Group Code"; Rec."Group Code") { }
                field(Qty; Rec.Qty) { }
            }
        }
    }
    trigger OnOpenPage()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('o');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('r' + Rec.Book);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('c' + Rec.Book);
    end;
}


page 65048 "LT PRR Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRR Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Plain; Rec.Plain) { }
                field(Cmd; Rec.Cmd) { }
                field("Cmd Sub"; Rec."Cmd Sub") { }
                field(PgPlain; PgPlainV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPlainV);
                    end;
                }
                field(PgPartUpd; PgPartUpdV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPartUpdV);
                        CurrPage.Lines.Page.Update(false);
                    end;
                }
                field(PgUpdBefore; PgUpdBeforeV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        CurrPage.Update(false);
                        Ops.Run(Rec, PgUpdBeforeV);
                    end;
                }
                field(PgUpdAfter; PgUpdAfterV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgUpdAfterV);
                        CurrPage.Update(false);
                    end;
                }
            }
            part(Lines; "LT PRR Lines")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
        }
    }
    var
        PgPlainV: Text;
        PgPartUpdV: Text;
        PgUpdBeforeV: Text;
        PgUpdAfterV: Text;
}


page 65049 "LT PRR Card X"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRR Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Plain; Rec.Plain) { }
                field(Cmd; Rec.Cmd) { }
                field("Cmd Sub"; Rec."Cmd Sub") { }
                field(PgPlain; PgPlainV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPlainV);
                    end;
                }
                field(PgPartUpd; PgPartUpdV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPartUpdV);
                        CurrPage.Lines.Page.Update(false);
                    end;
                }
                field(PgUpdBefore; PgUpdBeforeV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        CurrPage.Update(false);
                        Ops.Run(Rec, PgUpdBeforeV);
                    end;
                }
                field(PgUpdAfter; PgUpdAfterV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgUpdAfterV);
                        CurrPage.Update(false);
                    end;
                }
            }
            part(Lines; "LT PRR Lines X")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
        }
    }
    var
        PgPlainV: Text;
        PgPartUpdV: Text;
        PgUpdBeforeV: Text;
        PgUpdAfterV: Text;
}


page 65050 "LT PRR Card Desc"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRR Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Plain; Rec.Plain) { }
                field(Cmd; Rec.Cmd) { }
                field("Cmd Sub"; Rec."Cmd Sub") { }
                field(PgPlain; PgPlainV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPlainV);
                    end;
                }
                field(PgPartUpd; PgPartUpdV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPartUpdV);
                        CurrPage.Lines.Page.Update(false);
                    end;
                }
                field(PgUpdBefore; PgUpdBeforeV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        CurrPage.Update(false);
                        Ops.Run(Rec, PgUpdBeforeV);
                    end;
                }
                field(PgUpdAfter; PgUpdAfterV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgUpdAfterV);
                        CurrPage.Update(false);
                    end;
                }
            }
            part(Lines; "LT PRR Lines Desc")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
        }
    }
    var
        PgPlainV: Text;
        PgPartUpdV: Text;
        PgUpdBeforeV: Text;
        PgUpdAfterV: Text;
}


page 65051 "LT PRR Card Const"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRR Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Plain; Rec.Plain) { }
                field(Cmd; Rec.Cmd) { }
                field("Cmd Sub"; Rec."Cmd Sub") { }
                field(PgPlain; PgPlainV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPlainV);
                    end;
                }
                field(PgPartUpd; PgPartUpdV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPartUpdV);
                        CurrPage.Lines.Page.Update(false);
                    end;
                }
                field(PgUpdBefore; PgUpdBeforeV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        CurrPage.Update(false);
                        Ops.Run(Rec, PgUpdBeforeV);
                    end;
                }
                field(PgUpdAfter; PgUpdAfterV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgUpdAfterV);
                        CurrPage.Update(false);
                    end;
                }
            }
            part(Lines; "LT PRR Lines")
            {
                SubPageLink = "Head No." = const('H2');
            }
        }
    }
    var
        PgPlainV: Text;
        PgPartUpdV: Text;
        PgUpdBeforeV: Text;
        PgUpdAfterV: Text;
}


page 65052 "LT PRR Card Flt"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRR Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Plain; Rec.Plain) { }
                field(Cmd; Rec.Cmd) { }
                field("Cmd Sub"; Rec."Cmd Sub") { }
                field(PgPlain; PgPlainV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPlainV);
                    end;
                }
                field(PgPartUpd; PgPartUpdV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPartUpdV);
                        CurrPage.Lines.Page.Update(false);
                    end;
                }
                field(PgUpdBefore; PgUpdBeforeV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        CurrPage.Update(false);
                        Ops.Run(Rec, PgUpdBeforeV);
                    end;
                }
                field(PgUpdAfter; PgUpdAfterV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgUpdAfterV);
                        CurrPage.Update(false);
                    end;
                }
            }
            part(Lines; "LT PRR Lines")
            {
                SubPageLink = "Head No." = filter('H1|H2');
            }
        }
    }
    var
        PgPlainV: Text;
        PgPartUpdV: Text;
        PgUpdBeforeV: Text;
        PgUpdAfterV: Text;
}


page 65053 "LT PRR Card Tmp"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRR Head";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Plain; Rec.Plain) { }
                field(Cmd; Rec.Cmd) { }
                field("Cmd Sub"; Rec."Cmd Sub") { }
                field(PgPlain; PgPlainV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPlainV);
                    end;
                }
                field(PgPartUpd; PgPartUpdV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPartUpdV);
                        CurrPage.Lines.Page.Update(false);
                    end;
                }
                field(PgUpdBefore; PgUpdBeforeV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        CurrPage.Update(false);
                        Ops.Run(Rec, PgUpdBeforeV);
                    end;
                }
                field(PgUpdAfter; PgUpdAfterV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgUpdAfterV);
                        CurrPage.Update(false);
                    end;
                }
            }
            part(Lines; "LT PRR Lines")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
        }
    }
    var
        PgPlainV: Text;
        PgPartUpdV: Text;
        PgUpdBeforeV: Text;
        PgUpdAfterV: Text;

    trigger OnOpenPage()
    var
        Head: Record "LT PRR Head";
    begin
        if Head.FindSet() then
            repeat
                Rec := Head;
                Rec.Insert();
            until Head.Next() = 0;
    end;
}


page 65054 "LT PRR Card E"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT PRR Head";
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field("Link No."; Rec."Link No.") { }
                field(Plain; Rec.Plain) { }
                field(Cmd; Rec.Cmd) { }
                field("Cmd Sub"; Rec."Cmd Sub") { }
                field(PgPlain; PgPlainV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPlainV);
                    end;
                }
                field(PgPartUpd; PgPartUpdV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgPartUpdV);
                        CurrPage.Lines.Page.Update(false);
                    end;
                }
                field(PgUpdBefore; PgUpdBeforeV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        CurrPage.Update(false);
                        Ops.Run(Rec, PgUpdBeforeV);
                    end;
                }
                field(PgUpdAfter; PgUpdAfterV)
                {
                    trigger OnValidate()
                    var
                        Ops: Codeunit "LT PRR Ops";
                    begin
                        Ops.Run(Rec, PgUpdAfterV);
                        CurrPage.Update(false);
                    end;
                }
            }
            part(Lines; "LT PRR Lines")
            {
                SubPageLink = "Head No." = field("Link No.");
            }
        }
    }
    var
        PgPlainV: Text;
        PgPartUpdV: Text;
        PgUpdBeforeV: Text;
        PgUpdAfterV: Text;
}


pageextension 65055 "LT PRR Card E Ext" extends "LT PRR Card E"
{
    layout
    {
        modify(Cmd)
        {
            trigger OnAfterValidate()
            var
                Ops: Codeunit "LT PRR Ops";
                Log: Codeunit "SH Trace";
            begin
                Log.Add('ext');
                if Rec.Cmd = 'EXTW' then
                    Ops.Run(Rec, 'MODALL');
            end;
        }
    }
}

