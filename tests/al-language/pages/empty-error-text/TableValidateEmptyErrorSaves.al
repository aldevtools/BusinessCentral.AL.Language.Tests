// BC Documentation: Error method; TestPage field SetValue
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dialog/dialog-error-string-joker-method
// Scope: in-scope
// BC versions: 27.5, 28.5, 29.0
// local object: own tables, table extension, pages, page extensions and subscribers in this file
// Fixtures used: Probe Observer.
// Probe: written against observed behavior of BC 28.5.
// Facts: after a SetValue that ended quietly on Error('') from the table trigger, a second SetValue on the page: the values,
//   the stored row and the trigger order, per route (OpenNew, blank line, Trap, modal page, linked part), page trigger,
//   insert property and write before the error. A trigger that ran Rec.Modify leaves the page not up-to-date: the next
//   save raises that error.

table 52400 "EES Tog"
{
    fields
    {
        field(1; Head; Code[20]) { }
        field(2; Line; Integer) { }
        field(3; Note; Text[30]) { }
        field(4; Flag; Boolean)
        {
            trigger OnValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'tab');
            end;
        }
        field(5; FlagOwn; Boolean)
        {
            trigger OnValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'tab');
            end;
        }
        field(6; Via; Boolean) { }
        field(7; Inner; Boolean)
        {
            trigger OnValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'via');
            end;
        }
    }
    keys { key(PK; Head, Line) { Clustered = true; } }

    procedure YN(B: Boolean): Text
    begin
        if B then
            exit('Y');
        exit('n');
    end;

    procedure Describe(): Text
    begin
        exit(Head + ',' + Format(Line) + ',' + Note + ',' + YN(Flag) + YN(FlagOwn) + YN(Via) + YN(Inner));
    end;
}

table 52401 "EES Head"
{
    fields { field(1; "Code"; Code[20]) { } }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 52402 "EES Db"
{
    fields { field(1; "Code"; Code[20]) { } field(2; Note; Text[30]) { } }
    keys { key(PK; "Code") { Clustered = true; } }
}

tableextension 52400 "EES Tog Ext" extends "EES Tog"
{
    fields
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'teB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'teA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'teB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'teA');
            end;
        }
    }
}

codeunit 52410 "EES Mode"
{
    SingleInstance = true;

    var
        Txt: Text;
        Raiser: Text;
        WriteKind: Text;

    procedure Setup(R: Text; W: Text)
    begin
        Raiser := R;
        WriteKind := W;
        Txt := '';
    end;

    procedure Add(S: Text)
    begin
        Txt += S + ';';
    end;

    procedure Take() R: Text
    begin
        R := Txt;
        Txt := '';
    end;

    procedure Hit(var Rec: Record "EES Tog"; Tag: Text)
    begin
        if Tag <> Raiser then
            exit;
        Add(Tag);
        DoWrite(Rec);
        Error('');
    end;

    local procedure DoWrite(var Rec: Record "EES Tog")
    var
        Other: Record "EES Tog";
        Db: Record "EES Db";
    begin
        case WriteKind of
            'ins':
                if Rec.Insert() then
                    Add('ins-ok')
                else
                    Add('ins-no');
            'mod':
                begin
                    Rec.Note := 'byMod';
                    if Rec.Modify() then
                        Add('mod-ok')
                    else
                        Add('mod-no');
                end;
            'del':
                if Rec.Delete() then
                    Add('del-ok')
                else
                    Add('del-no');
            'ren':
                if Rec.Rename(Rec.Head, Rec.Line + 100) then
                    Add('ren-ok')
                else
                    Add('ren-no');
            'oth':
                begin
                    Other.Get('H1', 20);
                    Other.Note := 'touched';
                    Other.Modify();
                    Other.Line := 90;
                    Other.Insert();
                end;
            'tbl', 'tblc':
                begin
                    Db."Code" := 'NEW';
                    Db.Insert();
                    Db.Get('S');
                    Db.Note := 'touched';
                    Db.Modify();
                    if WriteKind = 'tblc' then
                        Commit();
                end;
        end;
    end;
}

page 52420 "EES Card"
{
    PageType = Card;
    SourceTable = "EES Tog";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 52420 "EES Card Ext" extends "EES Card"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52421 "EES CardT"
{
    PageType = Card;
    SourceTable = "EES Tog";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('oninsert ' + Format(Rec.Line));
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('onmodify ' + Format(Rec.Line));
        exit(true);
    end;

    trigger OnAfterGetRecord()
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('get ' + Format(Rec.Line));
    end;

    trigger OnAfterGetCurrRecord()
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('curr ' + Format(Rec.Line));
    end;
}

pageextension 52421 "EES CardT Ext" extends "EES CardT"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52422 "EES CardD"
{
    PageType = Card;
    SourceTable = "EES Tog";
    ApplicationArea = All;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 52422 "EES CardD Ext" extends "EES CardD"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52423 "EES CardI"
{
    PageType = Card;
    SourceTable = "EES Tog";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('oninsert ' + Format(Rec.Line));
        exit(true);
    end;
}

pageextension 52423 "EES CardI Ext" extends "EES CardI"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52424 "EES CardK"
{
    PageType = Card;
    SourceTable = "EES Tog";
    ApplicationArea = All;
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            group(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 52424 "EES CardK Ext" extends "EES CardK"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52425 "EES CardN"
{
    PageType = Card;
    SourceTable = "EES Tog";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('new');
    end;
}

pageextension 52425 "EES CardN Ext" extends "EES CardN"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52426 "EES DLP"
{
    PageType = ListPart;
    SourceTable = "EES Tog";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

page 52427 "EES HDLP"
{
    PageType = Document;
    SourceTable = "EES Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            part(Lines; "EES DLP") { ApplicationArea = All; }
        }
    }
}

pageextension 52426 "EES DLP Ext" extends "EES DLP"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52428 "EES Doc"
{
    PageType = Document;
    SourceTable = "EES Tog";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 52427 "EES Doc Ext" extends "EES Doc"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52429 "EES LP"
{
    PageType = ListPart;
    SourceTable = "EES Tog";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

page 52430 "EES HLP"
{
    PageType = Card;
    SourceTable = "EES Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            part(Lines; "EES LP") { ApplicationArea = All; }
        }
    }
}

pageextension 52428 "EES LP Ext" extends "EES LP"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52431 "EES LPL"
{
    PageType = ListPart;
    SourceTable = "EES Tog";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

page 52432 "EES HLPL"
{
    PageType = Card;
    SourceTable = "EES Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            part(Lines; "EES LPL") { ApplicationArea = All; SubPageLink = Head = field("Code"); }
        }
    }
}

pageextension 52429 "EES LPL Ext" extends "EES LPL"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52433 "EES LPS"
{
    PageType = ListPart;
    SourceTable = "EES Tog";
    ApplicationArea = All;
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

page 52434 "EES HLPS"
{
    PageType = Card;
    SourceTable = "EES Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            part(Lines; "EES LPS") { ApplicationArea = All; SubPageLink = Head = field("Code"); }
        }
    }
}

pageextension 52430 "EES LPS Ext" extends "EES LPS"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52435 "EES List"
{
    PageType = List;
    SourceTable = "EES Tog";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 52431 "EES List Ext" extends "EES List"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52436 "EES ListT"
{
    PageType = List;
    SourceTable = "EES Tog";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('oninsert ' + Format(Rec.Line));
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('onmodify ' + Format(Rec.Line));
        exit(true);
    end;

    trigger OnAfterGetRecord()
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('get ' + Format(Rec.Line));
    end;

    trigger OnAfterGetCurrRecord()
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('curr ' + Format(Rec.Line));
    end;
}

pageextension 52432 "EES ListT Ext" extends "EES ListT"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52437 "EES ListD"
{
    PageType = List;
    SourceTable = "EES Tog";
    ApplicationArea = All;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 52433 "EES ListD Ext" extends "EES ListD"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52438 "EES ListI"
{
    PageType = List;
    SourceTable = "EES Tog";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('oninsert ' + Format(Rec.Line));
        exit(true);
    end;
}

pageextension 52434 "EES ListI Ext" extends "EES ListI"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52439 "EES ListK"
{
    PageType = List;
    SourceTable = "EES Tog";
    ApplicationArea = All;
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 52435 "EES ListK Ext" extends "EES ListK"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 52440 "EES ListN"
{
    PageType = List;
    SourceTable = "EES Tog";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Head; Rec.Head) { ApplicationArea = All; }
                field(Line; Rec.Line) { ApplicationArea = All; }
                field(Flag; Rec.Flag) { ApplicationArea = All; }
                field(FlagOwn; Rec.FlagOwn)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EES Mode";
                    begin
                        M.Add('page before');
                        Rec.Validate(Inner, not Rec.Inner);
                        M.Add('page after');
                    end;
                }
                field(Inner; Rec.Inner) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        M: Codeunit "EES Mode";
    begin
        M.Add('new');
    end;
}

pageextension 52436 "EES ListN Ext" extends "EES ListN"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EES Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

codeunit 52411 "EES Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"EES Card", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P1(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES Card", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P2(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES Card", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P3(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES Card", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P4(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardT", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P5(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardT", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P6(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardT", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P7(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardT", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P8(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardD", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P9(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardD", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P10(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardD", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P11(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardD", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P12(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardI", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P13(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardI", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P14(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardI", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P15(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardI", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P16(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardK", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P17(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardK", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P18(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardK", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P19(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardK", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P20(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardN", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P21(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardN", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P22(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardN", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P23(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES CardN", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P24(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES DLP", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P25(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES DLP", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P26(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES DLP", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P27(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES DLP", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P28(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES Doc", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P29(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES Doc", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P30(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES Doc", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P31(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES Doc", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P32(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES LP", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P33(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES LP", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P34(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES LP", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P35(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES LP", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P36(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES LPL", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P37(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES LPL", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P38(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES LPL", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P39(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES LPL", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P40(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES LPS", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P41(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES LPS", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P42(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES LPS", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P43(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES LPS", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P44(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES List", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P45(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES List", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P46(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES List", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P47(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES List", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P48(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListT", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P49(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListT", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P50(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListT", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P51(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListT", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P52(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListD", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P53(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListD", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P54(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListD", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P55(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListD", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P56(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListI", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P57(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListI", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P58(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListI", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P59(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListI", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P60(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListK", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P61(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListK", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P62(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListK", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P63(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListK", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P64(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListN", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P65(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListN", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P66(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListN", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P67(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EES ListN", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P68(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Table, Database::"EES Tog", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure T69(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'subB');
    end;

    [EventSubscriber(ObjectType::Table, Database::"EES Tog", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure T70(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'subA');
    end;

    [EventSubscriber(ObjectType::Table, Database::"EES Tog", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure T71(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'subB');
    end;

    [EventSubscriber(ObjectType::Table, Database::"EES Tog", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure T72(var Rec: Record "EES Tog")
    var
        M: Codeunit "EES Mode";
    begin
        M.Hit(Rec, 'subA');
    end;
}

codeunit 52412 "EES Tests 0"
{
    Subtype = Test;

    var
        M: Codeunit "EES Mode";
        R: Text;
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Tog: Record "EES Tog";
        Head: Record "EES Head";
        Db: Record "EES Db";
    begin
        Tog.DeleteAll();
        Head.DeleteAll();
        Db.DeleteAll();
        Tog.Head := 'H1';
        Tog.Line := 10;
        Tog.Flag := true;
        Tog.FlagOwn := true;
        Tog.Via := true;
        Tog.Inner := true;
        Tog.Insert();
        Tog.Line := 20;
        Tog.Insert();
        Head."Code" := 'H1';
        Head.Insert();
        Db."Code" := 'S';
        Db.Insert();
        Commit();
        ClearLastError();
        R := '';
    end;

    local procedure Rows() S: Text
    var
        Tog: Record "EES Tog";
        D: Record "EES Db";
    begin
        S := Format(Tog.Count()) + ':';
        if Tog.FindSet() then
            repeat
                S += '{' + Tog.Describe() + '}';
            until Tog.Next() = 0;
        S += ' x=';
        if D.FindSet() then
            repeat
                S += D."Code" + ':' + D.Note + ',';
            until D.Next() = 0;
    end;

    [TryFunction]
    local procedure Read_0(var TP: TestPage "EES Card")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_2(var TP: TestPage "EES CardD")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_3(var TP: TestPage "EES CardI")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_4(var TP: TestPage "EES CardK")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_5(var TP: TestPage "EES CardN")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_1(var TP: TestPage "EES CardT")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_6(var TP: TestPage "EES HDLP")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Lines.Line.Value() + ' ' + 'Flag=' + TP.Lines.Flag.Value() + ' ' + 'FlagOwn=' + TP.Lines.FlagOwn.Value() + ' ' + 'Via=' + TP.Lines.Via.Value() + ' ' + 'Inner=' + TP.Lines.Inner.Value() + ' ' + 'Note=' + TP.Lines.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_7(var TP: TestPage "EES Doc")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_8(var TP: TestPage "EES HLP")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Lines.Line.Value() + ' ' + 'Flag=' + TP.Lines.Flag.Value() + ' ' + 'FlagOwn=' + TP.Lines.FlagOwn.Value() + ' ' + 'Via=' + TP.Lines.Via.Value() + ' ' + 'Inner=' + TP.Lines.Inner.Value() + ' ' + 'Note=' + TP.Lines.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_9(var TP: TestPage "EES HLPL")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Lines.Line.Value() + ' ' + 'Flag=' + TP.Lines.Flag.Value() + ' ' + 'FlagOwn=' + TP.Lines.FlagOwn.Value() + ' ' + 'Via=' + TP.Lines.Via.Value() + ' ' + 'Inner=' + TP.Lines.Inner.Value() + ' ' + 'Note=' + TP.Lines.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_10(var TP: TestPage "EES HLPS")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Lines.Line.Value() + ' ' + 'Flag=' + TP.Lines.Flag.Value() + ' ' + 'FlagOwn=' + TP.Lines.FlagOwn.Value() + ' ' + 'Via=' + TP.Lines.Via.Value() + ' ' + 'Inner=' + TP.Lines.Inner.Value() + ' ' + 'Note=' + TP.Lines.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_11(var TP: TestPage "EES List")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_13(var TP: TestPage "EES ListD")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_14(var TP: TestPage "EES ListI")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_15(var TP: TestPage "EES ListK")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_16(var TP: TestPage "EES ListN")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_12(var TP: TestPage "EES ListT")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [Test]
    procedure CardD_tab_Flag_none_NewKey_Edit()
    var
        TP: TestPage "EES CardD";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_2(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_2(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,50,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardD_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EES CardD";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_2(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_2(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardD_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES CardD";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_2(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_2(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardI_tab_Flag_none_NewKey_Edit()
    var
        TP: TestPage "EES CardI";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_3(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_3(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=oninsert 50;tab; err=[] db=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,50,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardI_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES CardI";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_3(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_3(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardK_tab_Flag_none_NewKey_Edit()
    var
        TP: TestPage "EES CardK";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_4(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_4(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,50,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardK_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES CardK";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_4(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_4(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardN_tab_Flag_none_NewKey_Edit()
    var
        TP: TestPage "EES CardN";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_5(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_5(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre=new; quiet log=tab; err=[] db=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,50,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardN_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES CardN";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_5(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_5(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardT_tab_Flag_none_NewKey_Edit()
    var
        TP: TestPage "EES CardT";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_1(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_1(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre=get 10;curr 10;new;curr 0; quiet log=oninsert 50;tab; err=[] db=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,50,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=onmodify 50;');
        Observer.Verify();
    end;

    [Test]
    procedure CardT_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES CardT";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_1(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_1(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre=get 10;curr 10;get 10;curr 10; quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=onmodify 10;');
        Observer.Verify();
    end;

    [Test]
    procedure Card_tab_Flag_ins_Stored_Edit()
    var
        TP: TestPage "EES Card";
    begin
        Seed();
        M.Setup('tab', 'ins');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;ins-no; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Card_tab_Flag_none_OpenNew_Edit()
    var
        TP: TestPage "EES Card";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenNew();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Card_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES Card";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Card_tab_Flag_none_Stored_Modal')]
    procedure Card_tab_Flag_none_Stored_Modal()
    var
        Tog: Record "EES Tog";
    begin
        Seed();
        M.Setup('tab', 'none');
        Tog.Get('H1', 10);
        Page.RunModal(Page::"EES Card", Tog);
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure H_Card_tab_Flag_none_Stored_Modal(var TP: TestPage "EES Card")
    begin
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.OK().Invoke();
    end;

    [Test]
    procedure Card_tab_Flag_none_Stored_Trap()
    var
        TP: TestPage "EES Card";
        Tog: Record "EES Tog";
    begin
        Seed();
        M.Setup('tab', 'none');
        Tog.Get('H1', 10);
        TP.Trap();
        Page.Run(Page::"EES Card", Tog);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Card_tab_Flag_oth_Stored_Edit()
    var
        TP: TestPage "EES Card";
    begin
        Seed();
        M.Setup('tab', 'oth');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{H1,10,,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=3:{H1,10,,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=3:{H1,10,n2,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure DLP_tab_Flag_ins_Stored_Edit()
    var
        TP: TestPage "EES HDLP";
    begin
        Seed();
        M.Setup('tab', 'ins');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_6(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Lines.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_6(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;ins-no; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure DLP_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES HDLP";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_6(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Lines.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_6(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure DLP_tab_Flag_oth_Stored_Edit()
    var
        TP: TestPage "EES HDLP";
    begin
        Seed();
        M.Setup('tab', 'oth');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_6(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Lines.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_6(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{H1,10,,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=3:{H1,10,,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=3:{H1,10,n2,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_tab_Flag_ins_Stored_Edit()
    var
        TP: TestPage "EES Doc";
    begin
        Seed();
        M.Setup('tab', 'ins');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;ins-no; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES Doc";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_tab_Flag_oth_Stored_Edit()
    var
        TP: TestPage "EES Doc";
    begin
        Seed();
        M.Setup('tab', 'oth');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{H1,10,,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=3:{H1,10,,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=3:{H1,10,n2,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure LPL_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EES HLPL";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.Lines.New();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_9(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Lines.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_9(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{H1,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{H1,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure LPL_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES HLPL";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_9(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Lines.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_9(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure LPS_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EES HLPS";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.Lines.New();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_10(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Lines.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_10(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{H1,10,,YYYY}{H1,15,,nnnn}{H1,20,,YYYY} x=S:, ctl=Line=15 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{H1,10,,YYYY}{H1,15,n2,nnnn}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure LPS_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES HLPS";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_10(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Lines.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_10(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure LP_tab_Flag_ins_Stored_Edit()
    var
        TP: TestPage "EES HLP";
    begin
        Seed();
        M.Setup('tab', 'ins');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_8(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Lines.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_8(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;ins-no; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure LP_tab_Flag_none_OpenNew_Edit()
    var
        TP: TestPage "EES HLP";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenNew();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_8(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Lines.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_8(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure LP_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES HLP";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_8(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Lines.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_8(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure LP_tab_Flag_oth_Stored_Edit()
    var
        TP: TestPage "EES HLP";
    begin
        Seed();
        M.Setup('tab', 'oth');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_8(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Lines.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_8(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{H1,10,,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=3:{H1,10,,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=3:{H1,10,n2,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListD_tab_Flag_none_NewKey_Edit()
    var
        TP: TestPage "EES ListD";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_13(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_13(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,50,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListD_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EES ListD";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_13(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_13(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListD_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES ListD";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_13(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_13(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListI_tab_Flag_none_NewKey_Edit()
    var
        TP: TestPage "EES ListI";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_14(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_14(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=oninsert 50;tab; err=[] db=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,50,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListI_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EES ListI";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_14(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_14(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2=oninsert 0; db2=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListI_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES ListI";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_14(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_14(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListK_tab_Flag_none_NewKey_Edit()
    var
        TP: TestPage "EES ListK";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_15(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_15(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,50,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListK_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES ListK";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_15(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_15(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListN_tab_Flag_none_NewKey_Edit()
    var
        TP: TestPage "EES ListN";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_16(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_16(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre=new; quiet log=tab; err=[] db=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,50,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListN_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EES ListN";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_16(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_16(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre=new; quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListN_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES ListN";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_16(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_16(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListT_tab_Flag_none_NewKey_Edit()
    var
        TP: TestPage "EES ListT";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_12(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_12(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre=get 10;get 20;get 10;get 10;curr 10;new;curr 0; quiet log=oninsert 50;tab; err=[] db=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,50,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=onmodify 50;');
        Observer.Verify();
    end;

    [Test]
    procedure ListT_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EES ListT";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_12(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_12(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre=get 10;get 20;get 10;get 10;curr 10;new;curr 0; quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2=oninsert 0; db2=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=onmodify 0;');
        Observer.Verify();
    end;

    [Test]
    procedure ListT_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES ListT";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_12(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_12(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre=get 10;get 20;get 10;get 10;curr 10; quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=onmodify 10;');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_ins_Stored_Edit()
    var
        TP: TestPage "EES List";
    begin
        Seed();
        M.Setup('tab', 'ins');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;ins-no; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_none_Blank_Edit()
    var
        TP: TestPage "EES List";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.Last();
        R += 'next=' + Format(TP.Next()) + ' ';
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'next=Yes pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_List_tab_Flag_none_New_Modal')]
    procedure List_tab_Flag_none_New_Modal()
    var
        Tog: Record "EES Tog";
    begin
        Seed();
        M.Setup('tab', 'none');
        Tog.Get('H1', 10);
        Page.RunModal(Page::"EES List", Tog);
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure H_List_tab_Flag_none_New_Modal(var TP: TestPage "EES List")
    begin
        TP.New();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.OK().Invoke();
    end;

    [Test]
    procedure List_tab_Flag_none_New_Trap()
    var
        TP: TestPage "EES List";
        Tog: Record "EES Tog";
    begin
        Seed();
        M.Setup('tab', 'none');
        Tog.Get('H1', 10);
        TP.Trap();
        Page.Run(Page::"EES List", Tog);
        TP.New();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_none_OpenNew_Edit()
    var
        TP: TestPage "EES List";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenNew();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_none_Stored_Edit()
    var
        TP: TestPage "EES List";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_List_tab_Flag_none_Stored_Modal')]
    procedure List_tab_Flag_none_Stored_Modal()
    var
        Tog: Record "EES Tog";
    begin
        Seed();
        M.Setup('tab', 'none');
        Tog.Get('H1', 10);
        Page.RunModal(Page::"EES List", Tog);
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure H_List_tab_Flag_none_Stored_Modal(var TP: TestPage "EES List")
    begin
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.OK().Invoke();
    end;

    [Test]
    procedure List_tab_Flag_none_Stored_Trap()
    var
        TP: TestPage "EES List";
        Tog: Record "EES Tog";
    begin
        Seed();
        M.Setup('tab', 'none');
        Tog.Get('H1', 10);
        TP.Trap();
        Page.Run(Page::"EES List", Tog);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=2:{H1,10,n2,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_oth_Stored_Edit()
    var
        TP: TestPage "EES List";
    begin
        Seed();
        M.Setup('tab', 'oth');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{H1,10,,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= log2= db2=3:{H1,10,,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=n2  readlog2= closed=3:{H1,10,n2,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_mod_Stored_Edit()
    var
        TP: TestPage "EES List";
    begin
        Seed();
        M.Setup('tab', 'mod');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_11(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        asserterror
        begin
            TP.Note.SetValue('n2');
            TP.Close();
        end;
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'The changes to the EES Tog record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Head=''H1'',Line=''10''');
        Observer.Verify();
    end;

    [Test]
    procedure Card_tab_Flag_mod_Stored_Edit()
    var
        TP: TestPage "EES Card";
    begin
        Seed();
        M.Setup('tab', 'mod');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        asserterror
        begin
            TP.Note.SetValue('n2');
            TP.Close();
        end;
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'The changes to the EES Tog record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Head=''H1'',Line=''10''');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_tab_Flag_mod_Stored_Edit()
    var
        TP: TestPage "EES Doc";
    begin
        Seed();
        M.Setup('tab', 'mod');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        asserterror
        begin
            TP.Note.SetValue('n2');
            TP.Close();
        end;
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'The changes to the EES Tog record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Head=''H1'',Line=''10''');
        Observer.Verify();
    end;

    [Test]
    procedure LP_tab_Flag_mod_Stored_Edit()
    var
        TP: TestPage "EES HLP";
    begin
        Seed();
        M.Setup('tab', 'mod');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_8(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        asserterror
        begin
            TP.Lines.Note.SetValue('n2');
            TP.Close();
        end;
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'The changes to the EES Tog record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Head=''H1'',Line=''10''');
        Observer.Verify();
    end;

    [Test]
    procedure DLP_tab_Flag_mod_Stored_Edit()
    var
        TP: TestPage "EES HDLP";
    begin
        Seed();
        M.Setup('tab', 'mod');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_6(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        asserterror
        begin
            TP.Lines.Note.SetValue('n2');
            TP.Close();
        end;
        Observer.Observe('result', GetLastErrorText());
        Observer.Expect('result', 'The changes to the EES Tog record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\Head=''H1'',Line=''10''');
        Observer.Verify();
    end;

    [Test]
    procedure CardN_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EES CardN";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_5(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_5(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre=new; quiet log=tab; err=[] db=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardI_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EES CardI";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_3(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_3(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=oninsert 0;tab; err=[] db=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,0,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardK_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EES CardK";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_4(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_4(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{,10010,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10010 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,10010,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10010 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,10010,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListK_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EES ListK";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenEdit();
        TP.New();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_15(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Note.SetValue('n2');
        R += ' log2=' + M.Take();
        R += ' db2=' + Rows();
        if not Read_15(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog2=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= log2= db2=3:{,15,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=15 Flag=No FlagOwn=No Via=No Inner=No Note=n2  readlog2= closed=3:{,15,n2,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;
}
