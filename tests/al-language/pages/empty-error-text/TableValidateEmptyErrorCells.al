// BC Documentation: Error method; TestPage field SetValue
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/dialog/dialog-error-string-joker-method
// Scope: in-scope
// BC versions: 27.5, 28.5, 29.0
// local object: own tables, table extension, pages, page extensions and subscribers in this file
// Fixtures used: Probe Observer.
// Probe: written against observed behavior of BC 28.5.
// Facts: Error('') from a table trigger, a table or page validate event subscriber, a table or page extension trigger or
//   Rec.Validate in a control trigger ends the TestPage SetValue quietly: after writes in that trigger (they stay), on
//   stored and new rows, from OpenNew, the blank line, Trap, a modal page, a linked part, AutoSplitKey and DelayedInsert.
//   After New() without a key, a Card, Document and CardPart insert the row before the validation; a list does not.

table 81895 "EEC Tog"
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
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'tab');
            end;
        }
        field(5; FlagOwn; Boolean)
        {
            trigger OnValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'tab');
            end;
        }
        field(6; Via; Boolean) { }
        field(7; Inner; Boolean)
        {
            trigger OnValidate()
            var
                M: Codeunit "EEC Mode";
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

table 81896 "EEC Head"
{
    fields { field(1; "Code"; Code[20]) { } }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 81897 "EEC Db"
{
    fields { field(1; "Code"; Code[20]) { } field(2; Note; Text[30]) { } }
    keys { key(PK; "Code") { Clustered = true; } }
}

tableextension 81893 "EEC Tog Ext" extends "EEC Tog"
{
    fields
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'teB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'teA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'teB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'teA');
            end;
        }
    }
}

codeunit 81896 "EEC Mode"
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

    procedure Hit(var Rec: Record "EEC Tog"; Tag: Text)
    begin
        if Tag <> Raiser then
            exit;
        Add(Tag);
        DoWrite(Rec);
        Error('');
    end;

    local procedure DoWrite(var Rec: Record "EEC Tog")
    var
        Other: Record "EEC Tog";
        Db: Record "EEC Db";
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

page 81910 "EEC CP"
{
    PageType = CardPart;
    SourceTable = "EEC Tog";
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
                        M: Codeunit "EEC Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EEC Mode";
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

page 81911 "EEC HCP"
{
    PageType = Card;
    SourceTable = "EEC Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            part(Lines; "EEC CP") { ApplicationArea = All; }
        }
    }
}

pageextension 81892 "EEC CP Ext" extends "EEC CP"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 81912 "EEC CPL"
{
    PageType = CardPart;
    SourceTable = "EEC Tog";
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
                        M: Codeunit "EEC Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EEC Mode";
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

page 81913 "EEC HCPL"
{
    PageType = Card;
    SourceTable = "EEC Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            part(Lines; "EEC CPL") { ApplicationArea = All; SubPageLink = Head = field("Code"); }
        }
    }
}

pageextension 81893 "EEC CPL Ext" extends "EEC CPL"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 81914 "EEC Card"
{
    PageType = Card;
    SourceTable = "EEC Tog";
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
                        M: Codeunit "EEC Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EEC Mode";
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

pageextension 81894 "EEC Card Ext" extends "EEC Card"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 81915 "EEC CardT"
{
    PageType = Card;
    SourceTable = "EEC Tog";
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
                        M: Codeunit "EEC Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EEC Mode";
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
        M: Codeunit "EEC Mode";
    begin
        M.Add('new');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        M: Codeunit "EEC Mode";
    begin
        M.Add('oninsert ' + Format(Rec.Line));
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    var
        M: Codeunit "EEC Mode";
    begin
        M.Add('onmodify ' + Format(Rec.Line));
        exit(true);
    end;

    trigger OnAfterGetRecord()
    var
        M: Codeunit "EEC Mode";
    begin
        M.Add('get ' + Format(Rec.Line));
    end;

    trigger OnAfterGetCurrRecord()
    var
        M: Codeunit "EEC Mode";
    begin
        M.Add('curr ' + Format(Rec.Line));
    end;
}

pageextension 81895 "EEC CardT Ext" extends "EEC CardT"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 81916 "EEC Doc"
{
    PageType = Document;
    SourceTable = "EEC Tog";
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
                        M: Codeunit "EEC Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EEC Mode";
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

pageextension 81896 "EEC Doc Ext" extends "EEC Doc"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 81917 "EEC LPL"
{
    PageType = ListPart;
    SourceTable = "EEC Tog";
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
                        M: Codeunit "EEC Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EEC Mode";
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

page 81918 "EEC HLPL"
{
    PageType = Card;
    SourceTable = "EEC Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            part(Lines; "EEC LPL") { ApplicationArea = All; SubPageLink = Head = field("Code"); }
        }
    }
}

pageextension 81897 "EEC LPL Ext" extends "EEC LPL"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 81919 "EEC LPS"
{
    PageType = ListPart;
    SourceTable = "EEC Tog";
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
                        M: Codeunit "EEC Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EEC Mode";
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

page 81920 "EEC HLPS"
{
    PageType = Card;
    SourceTable = "EEC Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            part(Lines; "EEC LPS") { ApplicationArea = All; SubPageLink = Head = field("Code"); }
        }
    }
}

pageextension 81898 "EEC LPS Ext" extends "EEC LPS"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 81921 "EEC List"
{
    PageType = List;
    SourceTable = "EEC Tog";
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
                        M: Codeunit "EEC Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EEC Mode";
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

pageextension 81899 "EEC List Ext" extends "EEC List"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 81922 "EEC ListD"
{
    PageType = List;
    SourceTable = "EEC Tog";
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
                        M: Codeunit "EEC Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EEC Mode";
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

pageextension 81900 "EEC ListD Ext" extends "EEC ListD"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

page 81923 "EEC Wks"
{
    PageType = Worksheet;
    SourceTable = "EEC Tog";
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
                        M: Codeunit "EEC Mode";
                    begin
                        M.Add('page');
                    end;
                }
                field(Via; Rec.Via)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    var
                        M: Codeunit "EEC Mode";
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

pageextension 81901 "EEC Wks Ext" extends "EEC Wks"
{
    layout
    {
        modify(Flag)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
        modify(FlagOwn)
        {
            trigger OnBeforeValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxB');
            end;

            trigger OnAfterValidate()
            var
                M: Codeunit "EEC Mode";
            begin
                M.Hit(Rec, 'pxA');
            end;
        }
    }
}

codeunit 81897 "EEC Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"EEC CP", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P1(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC CP", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P2(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC CP", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P3(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC CP", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P4(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC CPL", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P5(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC CPL", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P6(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC CPL", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P7(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC CPL", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P8(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC Card", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P9(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC Card", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P10(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC Card", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P11(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC Card", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P12(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC CardT", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P13(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC CardT", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P14(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC CardT", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P15(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC CardT", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P16(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC Doc", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P17(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC Doc", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P18(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC Doc", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P19(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC Doc", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P20(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC LPL", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P21(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC LPL", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P22(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC LPL", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P23(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC LPL", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P24(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC LPS", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P25(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC LPS", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P26(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC LPS", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P27(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC LPS", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P28(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC List", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P29(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC List", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P30(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC List", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P31(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC List", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P32(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC ListD", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P33(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC ListD", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P34(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC ListD", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P35(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC ListD", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P36(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC Wks", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure P37(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC Wks", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure P38(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC Wks", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure P39(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psB');
    end;

    [EventSubscriber(ObjectType::Page, Page::"EEC Wks", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure P40(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'psA');
    end;

    [EventSubscriber(ObjectType::Table, Database::"EEC Tog", 'OnBeforeValidateEvent', 'Flag', false, false)]
    local procedure T41(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'subB');
    end;

    [EventSubscriber(ObjectType::Table, Database::"EEC Tog", 'OnAfterValidateEvent', 'Flag', false, false)]
    local procedure T42(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'subA');
    end;

    [EventSubscriber(ObjectType::Table, Database::"EEC Tog", 'OnBeforeValidateEvent', 'FlagOwn', false, false)]
    local procedure T43(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'subB');
    end;

    [EventSubscriber(ObjectType::Table, Database::"EEC Tog", 'OnAfterValidateEvent', 'FlagOwn', false, false)]
    local procedure T44(var Rec: Record "EEC Tog")
    var
        M: Codeunit "EEC Mode";
    begin
        M.Hit(Rec, 'subA');
    end;
}

codeunit 81898 "EEC Tests 0"
{
    Subtype = Test;

    var
        M: Codeunit "EEC Mode";
        R: Text;
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Tog: Record "EEC Tog";
        Head: Record "EEC Head";
        Db: Record "EEC Db";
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
        Tog: Record "EEC Tog";
        D: Record "EEC Db";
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
    local procedure Read_0(var TP: TestPage "EEC HCP")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Lines.Line.Value() + ' ' + 'Flag=' + TP.Lines.Flag.Value() + ' ' + 'FlagOwn=' + TP.Lines.FlagOwn.Value() + ' ' + 'Via=' + TP.Lines.Via.Value() + ' ' + 'Inner=' + TP.Lines.Inner.Value() + ' ' + 'Note=' + TP.Lines.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_1(var TP: TestPage "EEC HCPL")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Lines.Line.Value() + ' ' + 'Flag=' + TP.Lines.Flag.Value() + ' ' + 'FlagOwn=' + TP.Lines.FlagOwn.Value() + ' ' + 'Via=' + TP.Lines.Via.Value() + ' ' + 'Inner=' + TP.Lines.Inner.Value() + ' ' + 'Note=' + TP.Lines.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_2(var TP: TestPage "EEC Card")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_3(var TP: TestPage "EEC CardT")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_4(var TP: TestPage "EEC Doc")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_5(var TP: TestPage "EEC HLPL")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Lines.Line.Value() + ' ' + 'Flag=' + TP.Lines.Flag.Value() + ' ' + 'FlagOwn=' + TP.Lines.FlagOwn.Value() + ' ' + 'Via=' + TP.Lines.Via.Value() + ' ' + 'Inner=' + TP.Lines.Inner.Value() + ' ' + 'Note=' + TP.Lines.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_6(var TP: TestPage "EEC HLPS")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Lines.Line.Value() + ' ' + 'Flag=' + TP.Lines.Flag.Value() + ' ' + 'FlagOwn=' + TP.Lines.FlagOwn.Value() + ' ' + 'Via=' + TP.Lines.Via.Value() + ' ' + 'Inner=' + TP.Lines.Inner.Value() + ' ' + 'Note=' + TP.Lines.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_7(var TP: TestPage "EEC List")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_8(var TP: TestPage "EEC ListD")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [TryFunction]
    local procedure Read_9(var TP: TestPage "EEC Wks")
    begin
        R += ' ctl=';
        R += 'Line=' + TP.Line.Value() + ' ' + 'Flag=' + TP.Flag.Value() + ' ' + 'FlagOwn=' + TP.FlagOwn.Value() + ' ' + 'Via=' + TP.Via.Value() + ' ' + 'Inner=' + TP.Inner.Value() + ' ' + 'Note=' + TP.Note.Value() + ' ';
    end;

    [Test]
    procedure List_tab_Flag_ins_Stored_Edit()
    var
        TP: TestPage "EEC List";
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;ins-no; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_mod_Stored_Edit()
    var
        TP: TestPage "EEC List";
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;mod-ok; err=[] db=2:{H1,10,byMod,nYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,byMod,nYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_del_Stored_Edit()
    var
        TP: TestPage "EEC List";
    begin
        Seed();
        M.Setup('tab', 'del');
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;del-ok; err=[] db=1:{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=1:{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_ren_Stored_Edit()
    var
        TP: TestPage "EEC List";
    begin
        Seed();
        M.Setup('tab', 'ren');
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;ren-ok; err=[] db=2:{H1,20,,YYYY}{H1,110,,nYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,20,,YYYY}{H1,110,,nYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_oth_Stored_Edit()
    var
        TP: TestPage "EEC List";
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{H1,10,,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=3:{H1,10,,YYYY}{H1,20,touched,YYYY}{H1,90,touched,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_tbl_Stored_Edit()
    var
        TP: TestPage "EEC List";
    begin
        Seed();
        M.Setup('tab', 'tbl');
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=NEW:,S:touched, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=NEW:,S:touched, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_tblc_Stored_Edit()
    var
        TP: TestPage "EEC List";
    begin
        Seed();
        M.Setup('tab', 'tblc');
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=NEW:,S:touched, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=NEW:,S:touched, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_ins_NewKey_Edit()
    var
        TP: TestPage "EEC List";
    begin
        Seed();
        M.Setup('tab', 'ins');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;ins-no; err=[] db=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_mod_NewKey_Edit()
    var
        TP: TestPage "EEC List";
    begin
        Seed();
        M.Setup('tab', 'mod');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;mod-ok; err=[] db=3:{,50,byMod,Ynnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,50,byMod,Ynnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_ren_NewKey_Edit()
    var
        TP: TestPage "EEC List";
    begin
        Seed();
        M.Setup('tab', 'ren');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;ren-ok; err=[] db=3:{,150,,Ynnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,150,,Ynnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EEC List";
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
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_none_OpenNew_Edit()
    var
        TP: TestPage "EEC List";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenNew();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_tab_Flag_none_Blank_Edit()
    var
        TP: TestPage "EEC List";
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
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'next=Yes pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_psB_FlagOwn_none_Stored_Edit()
    var
        TP: TestPage "EEC List";
    begin
        Seed();
        M.Setup('psB', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.FlagOwn.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=psB; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_psA_FlagOwn_none_Stored_Edit()
    var
        TP: TestPage "EEC List";
    begin
        Seed();
        M.Setup('psA', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.FlagOwn.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=page;psA; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_pxB_FlagOwn_none_Stored_Edit()
    var
        TP: TestPage "EEC List";
    begin
        Seed();
        M.Setup('pxB', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.FlagOwn.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=pxB; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure List_pxA_FlagOwn_none_Stored_Edit()
    var
        TP: TestPage "EEC List";
    begin
        Seed();
        M.Setup('pxA', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.FlagOwn.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_7(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=page;pxA; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Card_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EEC Card";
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Card_tab_Flag_ren_New_Edit()
    var
        TP: TestPage "EEC Card";
    begin
        Seed();
        M.Setup('tab', 'ren');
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;ren-ok; err=[] db=3:{,100,,Ynnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,100,,Ynnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Card_tab_Flag_none_OpenNew_Edit()
    var
        TP: TestPage "EEC Card";
    begin
        Seed();
        M.Setup('tab', 'none');
        TP.OpenNew();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_2(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Card_tab_Flag_ins_NewKey_Edit()
    var
        TP: TestPage "EEC Card";
    begin
        Seed();
        M.Setup('tab', 'ins');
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab;ins-no; err=[] db=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Card_psA_FlagOwn_none_NewKey_Edit()
    var
        TP: TestPage "EEC Card";
    begin
        Seed();
        M.Setup('psA', 'none');
        TP.OpenEdit();
        TP.New();
        TP.Line.SetValue(50);
        R += 'pre=' + M.Take();
        TP.FlagOwn.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_2(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=page;psA; err=[] db=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Card_tab_Flag_none_Stored_Trap()
    var
        TP: TestPage "EEC Card";
        Tog: Record "EEC Tog";
    begin
        Seed();
        M.Setup('tab', 'none');
        Tog.Get('H1', 10);
        TP.Trap();
        Page.Run(Page::"EEC Card", Tog);
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_2(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Card_tab_Flag_none_Stored_Modal')]
    procedure Card_tab_Flag_none_Stored_Modal()
    var
        Tog: Record "EEC Tog";
    begin
        Seed();
        M.Setup('tab', 'none');
        Tog.Get('H1', 10);
        Page.RunModal(Page::"EEC Card", Tog);
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure H_Card_tab_Flag_none_Stored_Modal(var TP: TestPage "EEC Card")
    begin
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_2(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('H_Card_tab_Flag_none_New_Modal')]
    procedure Card_tab_Flag_none_New_Modal()
    var
        Tog: Record "EEC Tog";
    begin
        Seed();
        M.Setup('tab', 'none');
        Tog.Get('H1', 10);
        Page.RunModal(Page::"EEC Card", Tog);
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure H_Card_tab_Flag_none_New_Modal(var TP: TestPage "EEC Card")
    begin
        TP.New();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(true);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_2(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.OK().Invoke();
    end;

    [Test]
    procedure Card_via_Via_none_Stored_Edit()
    var
        TP: TestPage "EEC Card";
    begin
        Seed();
        M.Setup('via', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Via.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_2(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=page before;via; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardT_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EEC CardT";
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre=get 10;curr 10;new;curr 0; quiet log=oninsert 0;tab; err=[] db=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CardT_tab_Flag_none_NewKey_Edit()
    var
        TP: TestPage "EEC CardT";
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre=get 10;curr 10;new;curr 0; quiet log=oninsert 50;tab; err=[] db=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=50 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,50,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EEC Doc";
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_psB_Flag_none_Stored_Edit()
    var
        TP: TestPage "EEC Doc";
    begin
        Seed();
        M.Setup('psB', 'none');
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=psB; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_pxA_Flag_none_Stored_Edit()
    var
        TP: TestPage "EEC Doc";
    begin
        Seed();
        M.Setup('pxA', 'none');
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
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=pxA; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_via_Via_none_Stored_Edit()
    var
        TP: TestPage "EEC Doc";
    begin
        Seed();
        M.Setup('via', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Via.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_4(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=page before;via; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure Wks_psA_Flag_none_Stored_Edit()
    var
        TP: TestPage "EEC Wks";
    begin
        Seed();
        M.Setup('psA', 'none');
        TP.OpenEdit();
        TP.First();
        R += 'pre=' + M.Take();
        TP.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_9(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=psA; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CP_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EEC HCP";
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
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CP_pxB_Flag_none_Stored_Edit()
    var
        TP: TestPage "EEC HCP";
    begin
        Seed();
        M.Setup('pxB', 'none');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Flag.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=pxB; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CP_via_Via_none_Stored_Edit()
    var
        TP: TestPage "EEC HCP";
    begin
        Seed();
        M.Setup('via', 'none');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Via.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_0(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=page before;via; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure CPL_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EEC HCPL";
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
        if not Read_1(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=3:{H1,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=3:{H1,0,,nnnn}{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure LPL_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EEC HLPL";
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
        if not Read_5(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure LPS_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EEC HLPS";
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
        if not Read_6(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure LPL_via_Via_none_Stored_Edit()
    var
        TP: TestPage "EEC HLPL";
    begin
        Seed();
        M.Setup('via', 'none');
        TP.OpenEdit();
        TP.Lines.First();
        R += 'pre=' + M.Take();
        TP.Lines.Via.SetValue(false);
        R += ' quiet log=' + M.Take();
        R += ' err=[' + GetLastErrorText() + ']';
        R += ' db=' + Rows();
        if not Read_5(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=page before;via; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=10 Flag=Yes FlagOwn=Yes Via=Yes Inner=Yes Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;

    [Test]
    procedure ListD_tab_Flag_none_New_Edit()
    var
        TP: TestPage "EEC ListD";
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
        if not Read_8(TP) then
            R += ' read failed: ' + GetLastErrorText();
        R += ' readlog=' + M.Take();
        TP.Close();
        R += ' closed=' + Rows() + ' endlog=' + M.Take();
        Observer.Observe('result', R);
        Observer.Expect('result', 'pre= quiet log=tab; err=[] db=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, ctl=Line=0 Flag=No FlagOwn=No Via=No Inner=No Note=  readlog= closed=2:{H1,10,,YYYY}{H1,20,,YYYY} x=S:, endlog=');
        Observer.Verify();
    end;
}
