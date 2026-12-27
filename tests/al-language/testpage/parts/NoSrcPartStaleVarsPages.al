// Pages, tables, enum and log of NoSrcPartStaleVars.al (al-runner issue 11165).

// local object: an enum of this probe's own, for a page variable of an enum type.
enum 64191 "TP NSV Kind"
{
    value(0; Zero) { }
    value(1; One) { }
    value(2; Two) { }
    value(3; Three) { }
}

// local object: a part without a SourceTable that shows variables of many types, set without CurrPage.Update.
page 64191 "TP NSV Var Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(TextCtl; TextVar)
            {
                ApplicationArea = All;
                Caption = 'TextCtl';
            }
            field(CodeCtl; CodeVar)
            {
                ApplicationArea = All;
                Caption = 'CodeCtl';
            }
            field(DateCtl; DateVar)
            {
                ApplicationArea = All;
                Caption = 'DateCtl';
            }
            field(TimeCtl; TimeVar)
            {
                ApplicationArea = All;
                Caption = 'TimeCtl';
            }
            field(DateTimeCtl; DateTimeVar)
            {
                ApplicationArea = All;
                Caption = 'DateTimeCtl';
            }
            field(BigCtl; BigVar)
            {
                ApplicationArea = All;
                Caption = 'BigCtl';
            }
            field(OptionCtl; OptionVar)
            {
                ApplicationArea = All;
                Caption = 'OptionCtl';
            }
            field(EnumCtl; EnumVar)
            {
                ApplicationArea = All;
                Caption = 'EnumCtl';
            }
            field(ElementCtl; ArrayVar[2])
            {
                ApplicationArea = All;
                Caption = 'ElementCtl';
            }
            field(ExprCtl; 'x ' + TextVar)
            {
                ApplicationArea = All;
                Caption = 'ExprCtl';
            }
            field(ShownFirstCtl; FirstText)
            {
                ApplicationArea = All;
                Caption = 'ShownFirstCtl';
                Visible = FirstVisible;
            }
            field(ShownSecondCtl; SecondText)
            {
                ApplicationArea = All;
                Caption = 'ShownSecondCtl';
                Visible = SecondVisible;
            }
        }
    }

    procedure SetQuiet(SourceRow: Record "ALT Universal")
    var
        Number: Integer;
    begin
        Number := SourceRow."Entry No.";
        TextVar := SourceRow."Text Field";
        CodeVar := SourceRow."Text Field";
        DateVar := DMY2Date(Number, 3, 2020);
        TimeVar := 100000T + Number * 60000;
        DateTimeVar := CreateDateTime(DateVar, TimeVar);
        BigVar := 5000000000L + Number;
        OptionVar := Number;
        EnumVar := Enum::"TP NSV Kind".FromInteger(Number);
        ArrayVar[1] := 'first ' + SourceRow."Text Field";
        ArrayVar[2] := 'second ' + SourceRow."Text Field";
        FirstText := 'f ' + SourceRow."Text Field";
        SecondText := 's ' + SourceRow."Text Field";
        FirstVisible := Number = 1;
        SecondVisible := Number = 2;
        Log.Add('V');
    end;

    var
        Log: Codeunit "TP NSV Log";
        TextVar: Text;
        CodeVar: Code[20];
        DateVar: Date;
        TimeVar: Time;
        DateTimeVar: DateTime;
        BigVar: BigInteger;
        OptionVar: Option Zero,One,Two,Three;
        EnumVar: Enum "TP NSV Kind";
        ArrayVar: array[3] of Text[50];
        FirstText: Text;
        SecondText: Text;
        FirstVisible: Boolean;
        SecondVisible: Boolean;
}

// local object: a Document host whose row trigger hands the row to the part with the variables.
page 64192 "TP NSV Var Doc"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(VarPart; "TP NSV Var Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('a');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c');
        CurrPage.VarPart.Page.SetQuiet(Rec);
    end;

    var
        Log: Codeunit "TP NSV Log";
}

// local object: a part without a SourceTable with one Text variable, shared by the hosts over the extended tables.
page 64193 "TP NSV Text Part"
{
    PageType = CardPart;
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(TextCtl; TextVar)
            {
                ApplicationArea = All;
                Caption = 'TextCtl';
            }
        }
    }

    procedure SetQuiet(NewText: Text)
    begin
        TextVar := NewText;
        Log.Add('V');
    end;

    var
        Log: Codeunit "TP NSV Log";
        TextVar: Text;
}

// local object: a row table that only an extension with no trigger (the control) extends.
table 64191 "TP NSV Plain Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[50]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: an extension with no trigger (the control).
tableextension 64191 "TP NSV Plain Ext" extends "TP NSV Plain Row"
{
    fields
    {
        field(50000; Extra; Integer) { }
    }
}

// local object: a Document host over that table whose row trigger hands the row to the part.
page 64194 "TP NSV Plain Doc"
{
    PageType = Document;
    SourceTable = "TP NSV Plain Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(NoteCtl; Rec.Note)
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(TextPart; "TP NSV Text Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('a');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c');
        CurrPage.TextPart.Page.SetQuiet('R' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSV Log";
}

// local object: a row table that only an extension with OnModify extends.
table 64192 "TP NSV OnMod Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[50]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: an extension with OnModify.
tableextension 64192 "TP NSV OnMod Ext" extends "TP NSV OnMod Row"
{
    trigger OnModify()
    var
        Log: Codeunit "TP NSV Log";
    begin
        Log.Add('M');
    end;
}

// local object: a Document host over that table whose row trigger hands the row to the part.
page 64195 "TP NSV OnMod Doc"
{
    PageType = Document;
    SourceTable = "TP NSV OnMod Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(NoteCtl; Rec.Note)
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(TextPart; "TP NSV Text Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('a');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c');
        CurrPage.TextPart.Page.SetQuiet('R' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSV Log";
}

// local object: a row table that only an extension with OnBeforeModify extends.
table 64193 "TP NSV BefMod Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[50]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: an extension with OnBeforeModify.
tableextension 64193 "TP NSV BefMod Ext" extends "TP NSV BefMod Row"
{
    trigger OnBeforeModify()
    var
        Log: Codeunit "TP NSV Log";
    begin
        Log.Add('B');
    end;
}

// local object: a Document host over that table whose row trigger hands the row to the part.
page 64196 "TP NSV BefMod Doc"
{
    PageType = Document;
    SourceTable = "TP NSV BefMod Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(NoteCtl; Rec.Note)
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(TextPart; "TP NSV Text Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('a');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c');
        CurrPage.TextPart.Page.SetQuiet('R' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSV Log";
}

// local object: a row table that only an extension with OnAfterModify extends.
table 64194 "TP NSV AftMod Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[50]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: an extension with OnAfterModify.
tableextension 64194 "TP NSV AftMod Ext" extends "TP NSV AftMod Row"
{
    trigger OnAfterModify()
    var
        Log: Codeunit "TP NSV Log";
    begin
        Log.Add('F');
    end;
}

// local object: a Document host over that table whose row trigger hands the row to the part.
page 64197 "TP NSV AftMod Doc"
{
    PageType = Document;
    SourceTable = "TP NSV AftMod Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(NoteCtl; Rec.Note)
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(TextPart; "TP NSV Text Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('a');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c');
        CurrPage.TextPart.Page.SetQuiet('R' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSV Log";
}

// local object: a row table that only an extension with OnAfterValidate on the typed field extends.
table 64195 "TP NSV Valid Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[50]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: an extension with OnAfterValidate on the typed field.
tableextension 64195 "TP NSV Valid Ext" extends "TP NSV Valid Row"
{
    fields
    {
        modify(Note)
        {
            trigger OnAfterValidate()
            var
                Log: Codeunit "TP NSV Log";
            begin
                Log.Add('v');
            end;
        }
    }
}

// local object: a Document host over that table whose row trigger hands the row to the part.
page 64198 "TP NSV Valid Doc"
{
    PageType = Document;
    SourceTable = "TP NSV Valid Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field(NoteCtl; Rec.Note)
                {
                    ApplicationArea = All;
                }
            }
        }
        area(FactBoxes)
        {
            part(TextPart; "TP NSV Text Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Nothing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A');
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('a');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c');
        CurrPage.TextPart.Page.SetQuiet('R' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSV Log";
}

// local object: the trigger order each step observes; a log of this codeunit's own, so no SingleInstance state is shared.
codeunit 64192 "TP NSV Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry;
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}
