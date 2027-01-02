// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope (Cloud). TestPage only, no UI handlers.
// Area: TestField.SetValue on a control bound to an element of a page array (field(ElemCode; Codes[3])) whose OnValidate changes Rec in
//   code, as Microsoft's ShortcutDimCode[3] does, and what the page saves of that change at the next step (al-runner issue 9077).
// local object: page types, page properties, page triggers and the table's OnModify are under test; the log must outlive the page.
// Objects: tables 92382 and 92383, codeunit 92382 (log, used by test codeunit 92383 only), pages 92382-92394 and 91882-91889
//   (one page type, property and trigger set each), 92395-92397 and 91890 (hosts with a linked part), page extension 92382, test codeunit 92383.
// Test names: <page>_<steps>. Elem is SetValue on the array element, Plain the same on a plain page variable with the same code,
//   RowField a SetValue on a field of Rec, NextVariable a variable control whose OnValidate logs the stored rows, Landing no GoToRecord
//   after OpenEdit. Every step logs the stored rows (<line>:<set>/<text>); pM is OnModifyRecord and tM the table's OnModify, both with xRec.
// Result: an array element does what a plain page variable does. The change is saved by the next step that leaves the row or the page and
//   before the OnValidate of another variable control. DelayedInsert = true saves nothing before another control; a second SetValue of
//   the same control saves nothing in between; First and Previous on the first row of a repeater, and First on the host of the part, save
//   nothing and keep the edit. On a List or ListPart without OnAfterGetRecord the save sees xRec with the new value.
// Not covered: Option elements, two-dimensional arrays, elements in a page extension, temporary source tables, modal pages, OpenView,
//   pages with OnFindRecord or OnNextRecord, ModifyAllowed = false.
// BC versions: 27.5+

table 92382 "LT AEC Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Doc; Code[20]) { }
        field(2; LineNo; Integer) { }
        field(3; Txt; Text[30]) { }
        field(4; SetId; Integer) { }
    }

    keys
    {
        key(PK; Doc, LineNo) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LT AEC Log";
    begin
        Log.Add('tM ' + Shown() + ' x=' + xRec.Shown());
        if Txt = 'bad' then
            Error('bad row');
    end;

    procedure SetFromCode(var NewCode: Code[20])
    begin
        ChangeSet(NewCode, SetId);
    end;

    procedure Shown(): Text
    begin
        exit(StrSubstNo('%1:%2/%3', LineNo, SetId, Txt));
    end;

    local procedure ChangeSet(NewCode: Code[20]; var NewSet: Integer)
    begin
        if NewCode = '43' then
            NewSet := 43
        else
            NewSet := 100 + StrLen(NewCode);
    end;
}

table 92383 "LT AEC Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Doc; Code[20]) { }
        field(2; Note; Text[30]) { }
    }

    keys
    {
        key(PK; Doc) { Clustered = true; }
    }
}

codeunit 92382 "LT AEC Log"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Start()
    begin
        Lines := '';
    end;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Trace(): Text
    begin
        exit(Lines);
    end;

    procedure Db() Result: Text
    var
        Line: Record "LT AEC Line";
    begin
        Result := 'db';
        if Line.FindSet() then
            repeat
                Result += ' ' + Line.Shown();
            until Line.Next() = 0;
    end;
}

page 92382 "LT AEC Lines"
{
    PageType = ListPart;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;
    AutoSplitKey = true;
    DelayedInsert = true;
    LinksAllowed = false;
    MultipleNewLines = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92383 "LT AEC Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92384 "LT AEC Plain Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92385 "LT AEC List"
{
    PageType = List;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92386 "LT AEC Plain List"
{
    PageType = List;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92387 "LT AEC Card"
{
    PageType = Card;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92388 "LT AEC Plain Card"
{
    PageType = Card;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92389 "LT AEC Header Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92390 "LT AEC Extended List"
{
    PageType = List;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92391 "LT AEC Plain Lines"
{
    PageType = ListPart;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92392 "LT AEC Delayed Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;
    AutoSplitKey = true;
    DelayedInsert = true;
    LinksAllowed = false;
    MultipleNewLines = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92393 "LT AEC Delayed List"
{
    PageType = List;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = true;
    AutoSplitKey = true;
    DelayedInsert = true;
    LinksAllowed = false;
    MultipleNewLines = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92394 "LT AEC Only Delayed Lines"
{
    PageType = ListPart;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 91882 "LT AEC Full Lines"
{
    PageType = ListPart;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;
    AutoSplitKey = true;
    DelayedInsert = true;
    LinksAllowed = false;
    MultipleNewLines = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;


    trigger OnInit()
    begin
        Opened := 1;
    end;

    trigger OnOpenPage()
    begin
        Opened += 1;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Opened += 1;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Clear(Codes);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Opened := 0;
    end;
    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
        Opened: Integer;
}

page 91883 "LT AEC No Read Lines"
{
    PageType = ListPart;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;
    AutoSplitKey = true;
    DelayedInsert = true;
    LinksAllowed = false;
    MultipleNewLines = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 91884 "LT AEC No Read Plain Lines"
{
    PageType = ListPart;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 91885 "LT AEC Full List"
{
    PageType = List;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;


    trigger OnInit()
    begin
        Opened := 1;
    end;

    trigger OnOpenPage()
    begin
        Opened += 1;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Opened += 1;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Clear(Codes);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Opened := 0;
    end;
    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
        Opened: Integer;
}

page 91886 "LT AEC Full Card"
{
    PageType = Card;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;


    trigger OnInit()
    begin
        Opened := 1;
    end;

    trigger OnOpenPage()
    begin
        Opened += 1;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Opened += 1;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Clear(Codes);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Opened := 0;
    end;
    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
        Opened: Integer;
}

page 91887 "LT AEC Full Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;


    trigger OnInit()
    begin
        Opened := 1;
    end;

    trigger OnOpenPage()
    begin
        Opened += 1;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Opened += 1;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Clear(Codes);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Opened := 0;
    end;
    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
        Opened: Integer;
}

page 91888 "LT AEC No Read Header"
{
    PageType = Worksheet;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 91889 "LT AEC View List"
{
    PageType = List;
    SourceTable = "LT AEC Line";
    ApplicationArea = All;
    UsageCategory = None;
    DeleteAllowed = false;
    Editable = true;
    InsertAllowed = false;
    PopulateAllFields = true;
    RefreshOnActivate = true;
    SourceTableView = sorting(Doc, LineNo) where(Doc = filter(<> ''));

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
                field(ElemCode; Codes[3])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(Codes[3]);
                    end;
                }
                field(PlainCode; PlainCode)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetFromCode(PlainCode);
                    end;
                }
                field(ElemText; Texts[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 11;
                    end;
                }
                field(ElemDecimal; Decimals[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 12;
                    end;
                }
                field(ElemInteger; Integers[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 13;
                    end;
                }
                field(ElemBoolean; Booleans[1])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 14;
                    end;
                }
                field(ElemDate; Dates[2])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 15;
                    end;
                }
                field(ElemQuiet; Codes[4])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('quiet');
                    end;
                }
                field(ElemSave; Codes[5])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 20; CurrPage.SaveRecord();
                    end;
                }
                field(ElemUpdate; Codes[6])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 21; CurrPage.Update();
                    end;
                }
                field(ElemModify; Codes[7])
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.SetId := 22; Rec.Modify();
                    end;
                }
                field(Look; Look)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('look ' + Log.Db());
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Peek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Clear(Codes);
        if Rec.SetId <> 0 then
            Codes[3] := Format(Rec.SetId);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pM ' + Rec.Shown() + ' x=' + xRec.Shown());
    end;

    var
        Log: Codeunit "LT AEC Log";
        Codes: array[8] of Code[20];
        Texts: array[2] of Text[30];
        Decimals: array[2] of Decimal;
        Integers: array[2] of Integer;
        Booleans: array[2] of Boolean;
        Dates: array[2] of Date;
        PlainCode: Code[20];
        Look: Boolean;
}

page 92395 "LT AEC Document"
{
    PageType = Document;
    SourceTable = "LT AEC Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(Doc; Rec.Doc) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "LT AEC Lines")
            {
                ApplicationArea = All;
                SubPageLink = Doc = field(Doc);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('host act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('hM ' + Rec.Note);
    end;

    var
        Log: Codeunit "LT AEC Log";
}

page 92396 "LT AEC Host Card"
{
    PageType = Card;
    SourceTable = "LT AEC Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(Doc; Rec.Doc) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "LT AEC Lines")
            {
                ApplicationArea = All;
                SubPageLink = Doc = field(Doc);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('host act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('hM ' + Rec.Note);
    end;

    var
        Log: Codeunit "LT AEC Log";
}

page 92397 "LT AEC Plain Document"
{
    PageType = Document;
    SourceTable = "LT AEC Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(Doc; Rec.Doc) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "LT AEC Plain Lines")
            {
                ApplicationArea = All;
                SubPageLink = Doc = field(Doc);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('host act ' + Log.Db());
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('hM ' + Rec.Note);
    end;

    var
        Log: Codeunit "LT AEC Log";
}

page 91890 "LT AEC Full Document"
{
    PageType = Document;
    SourceTable = "LT AEC Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(Doc; Rec.Doc) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
            part(Lines; "LT AEC Full Lines")
            {
                ApplicationArea = All;
                SubPageLink = Doc = field(Doc);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostPeek)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('host act ' + Log.Db());
                end;
            }
        }
    }


    trigger OnInit()
    begin
        Opened := 1;
    end;

    trigger OnOpenPage()
    begin
        Opened += 1;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Opened += 1;
    end;

    trigger OnAfterGetRecord()
    begin
        Opened += 1;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Opened += 1;
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Opened := 0;
    end;
    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('hM ' + Rec.Note);
    end;

    var
        Log: Codeunit "LT AEC Log";
        Opened: Integer;
}

pageextension 92382 "LT AEC Extended List Ext" extends "LT AEC Extended List"
{
    layout
    {
        addlast(Lines)
        {
            field(DocExt; Rec.Doc) { ApplicationArea = All; }
        }
    }
}

codeunit 92383 "LT AEC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT AEC Log";

    local procedure Initialize(var First: Record "LT AEC Line"; var Other: Record "LT AEC Line")
    var
        Head: Record "LT AEC Head";
    begin
        Head.DeleteAll();
        Head.Doc := 'D';
        Head.Note := '';
        Head.Insert();
        Other.DeleteAll();
        First.Init();
        First.Doc := 'D';
        First.LineNo := 10000;
        First.SetId := 43;
        First.Insert();
        Other := First;
        Other.LineNo := 20000;
        Other.SetId := 44;
        Other.Insert();
        Log.Start();
    end;

    local procedure Check(Expected: Text)
    begin
        Log.Add('end ' + Log.Db());
        if Log.Trace() <> Expected then
            Error('expected <%1> but the trace was <%2>', Expected, Log.Trace());
    end;

    [Test]
    procedure Lines_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Landing_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_RowField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Lines_RowField_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Lines_RowField_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_GoToKey_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.GoToKey('D', 20000)));
        Log.Add('GoToKey ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;GoToKey db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_Last_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Last()));
        Log.Add('Last ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Last db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_Previous_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Previous()));
        Log.Add('Previous ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;No;Previous db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_First_Read_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        Log.Add('shown ' + P.ElemCode.Value() + '/' + P.PlainCode.Value() + '/' + P.Txt.Value());
        Log.Add('Read ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;shown XY//;Read db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_First_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_First_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_First_RowField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Lines_SaveElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemSave.SetValue('V');
        Log.Add('SaveElem ' + Log.Db());
        P.Close();
        Check('pM 10000:20/ x=10000:43/;tM 10000:20/ x=10000:43/;SaveElem db 10000:20/ 20000:44/;end db 10000:20/ 20000:44/;');
    end;

    [Test]
    procedure Lines_UpdateElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemUpdate.SetValue('U');
        Log.Add('UpdateElem ' + Log.Db());
        P.Close();
        Check('pM 10000:21/ x=10000:43/;tM 10000:21/ x=10000:43/;UpdateElem db 10000:21/ 20000:44/;end db 10000:21/ 20000:44/;');
    end;

    [Test]
    procedure Lines_ModifyElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemModify.SetValue('M');
        Log.Add('ModifyElem ' + Log.Db());
        P.Close();
        Check('ModifyElem db 10000:22/ 20000:44/;pM 10000:22/ x=10000:22/;tM 10000:22/ x=10000:22/;end db 10000:22/ 20000:44/;');
    end;

    [Test]
    procedure Lines_QuietElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemQuiet.SetValue('Q');
        Log.Add('QuietElem ' + Log.Db());
        P.Close();
        Check('quiet;QuietElem db 10000:43/ 20000:44/;end db 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure Lines_New_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.New();
        Log.Add('New ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('New db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;end db 15000:102/ 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure Lines_New_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.New();
        Log.Add('New ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('New db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;end db 15000:102/typed 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_RowField_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_RowField_Previous_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        Log.Add(Format(P.Previous()));
        Log.Add('Previous ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;No;Previous db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_RowField_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Lines_RowField_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_Text_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemText.SetValue('XY');
        Log.Add('Text ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Text db 10000:43/ 20000:44/;pM 10000:11/ x=10000:43/;tM 10000:11/ x=10000:43/;end db 10000:11/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Text_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemText.SetValue('XY');
        Log.Add('Text ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Text db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure Lines_Elem_Filter_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Filter.SetFilter(LineNo, '20000');
        Log.Add('Filter ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Filter db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Plain_Filter_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Filter.SetFilter(LineNo, '20000');
        Log.Add('Filter ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Filter db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Plain_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Text_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemText.SetValue('XY');
        Log.Add('Text ' + Log.Db());
        P.Close();
        Check('Text db 10000:43/ 20000:44/;pM 10000:11/ x=10000:43/;tM 10000:11/ x=10000:43/;end db 10000:11/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Decimal_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemDecimal.SetValue(2.5);
        Log.Add('Decimal ' + Log.Db());
        P.Close();
        Check('Decimal db 10000:43/ 20000:44/;pM 10000:12/ x=10000:43/;tM 10000:12/ x=10000:43/;end db 10000:12/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Integer_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemInteger.SetValue(5);
        Log.Add('Integer ' + Log.Db());
        P.Close();
        Check('Integer db 10000:43/ 20000:44/;pM 10000:13/ x=10000:43/;tM 10000:13/ x=10000:43/;end db 10000:13/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Boolean_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemBoolean.SetValue(true);
        Log.Add('Boolean ' + Log.Db());
        P.Close();
        Check('Boolean db 10000:43/ 20000:44/;pM 10000:14/ x=10000:43/;tM 10000:14/ x=10000:43/;end db 10000:14/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Date_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemDate.SetValue(DMY2Date(2, 1, 2026));
        Log.Add('Date ' + Log.Db());
        P.Close();
        Check('Date db 10000:43/ 20000:44/;pM 10000:15/ x=10000:43/;tM 10000:15/ x=10000:43/;end db 10000:15/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Plain_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Plain_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Lines_Plain_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Worksheet_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Worksheet_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Worksheet_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Worksheet_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Worksheet_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Worksheet_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Worksheet_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Worksheet_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainWorksheet_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainWorksheet_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure PlainWorksheet_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainWorksheet_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainWorksheet_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainWorksheet_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainWorksheet_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainWorksheet_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Landing_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure List_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_RowField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure List_RowField_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure List_RowField_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;look db 10000:102/typed 20000:44/;NextVariable db 10000:102/typed 20000:44/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure List_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_GoToKey_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.GoToKey('D', 20000)));
        Log.Add('GoToKey ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;GoToKey db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_Last_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Last()));
        Log.Add('Last ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Last db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_Previous_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Previous()));
        Log.Add('Previous ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;No;Previous db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_First_Read_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        Log.Add('shown ' + P.ElemCode.Value() + '/' + P.PlainCode.Value() + '/' + P.Txt.Value());
        Log.Add('Read ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;shown XY//;Read db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_First_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_First_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_First_RowField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure List_Elem_First_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_SaveElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemSave.SetValue('V');
        Log.Add('SaveElem ' + Log.Db());
        P.Close();
        Check('pM 10000:20/ x=10000:43/;tM 10000:20/ x=10000:43/;SaveElem db 10000:20/ 20000:44/;end db 10000:20/ 20000:44/;');
    end;

    [Test]
    procedure List_UpdateElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemUpdate.SetValue('U');
        Log.Add('UpdateElem ' + Log.Db());
        P.Close();
        Check('pM 10000:21/ x=10000:43/;tM 10000:21/ x=10000:43/;UpdateElem db 10000:21/ 20000:44/;end db 10000:21/ 20000:44/;');
    end;

    [Test]
    procedure List_ModifyElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemModify.SetValue('M');
        Log.Add('ModifyElem ' + Log.Db());
        P.Close();
        Check('ModifyElem db 10000:22/ 20000:44/;pM 10000:22/ x=10000:22/;tM 10000:22/ x=10000:22/;end db 10000:22/ 20000:44/;');
    end;

    [Test]
    procedure List_QuietElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemQuiet.SetValue('Q');
        Log.Add('QuietElem ' + Log.Db());
        P.Close();
        Check('quiet;QuietElem db 10000:43/ 20000:44/;end db 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure List_New_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.New();
        Log.Add('New ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('New db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;end db 0:102/ 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure List_New_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.New();
        Log.Add('New ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('New db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;Elem db 0:0/typed 10000:43/ 20000:44/;pM 0:102/typed x=0:0/typed;tM 0:102/typed x=0:0/typed;end db 0:102/typed 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_RowField_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure List_Elem_RowField_Previous_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        Log.Add(Format(P.Previous()));
        Log.Add('Previous ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;No;Previous db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure List_Elem_RowField_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;look db 10000:102/typed 20000:44/;NextVariable db 10000:102/typed 20000:44/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure List_RowField_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;Yes;First db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure List_Elem_Text_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemText.SetValue('XY');
        Log.Add('Text ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Text db 10000:102/ 20000:44/;pM 10000:11/ x=10000:102/;tM 10000:11/ x=10000:102/;end db 10000:11/ 20000:44/;');
    end;

    [Test]
    procedure List_Text_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemText.SetValue('XY');
        Log.Add('Text ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Text db 10000:43/ 20000:44/;pM 10000:11/ x=10000:43/;tM 10000:11/ x=10000:43/;Elem db 10000:11/ 20000:44/;pM 10000:102/ x=10000:11/;tM 10000:102/ x=10000:11/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure List_Elem_Filter_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Filter.SetFilter(LineNo, '20000');
        Log.Add('Filter ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Filter db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Plain_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Plain_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_Plain_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure List_OtherRow_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.GoToRecord(Other);
        Log.Add('OtherRow ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('OtherRow db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:43/ 20000:102/;');
    end;

    [Test]
    procedure List_OtherRow_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.GoToRecord(Other);
        Log.Add('OtherRow ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('OtherRow db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;Yes;First db 10000:43/ 20000:102/;end db 10000:43/ 20000:102/;');
    end;

    [Test]
    procedure List_OtherRow_Elem_Previous_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.GoToRecord(Other);
        Log.Add('OtherRow ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Previous()));
        Log.Add('Previous ' + Log.Db());
        P.Close();
        Check('OtherRow db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;Yes;Previous db 10000:43/ 20000:102/;end db 10000:43/ 20000:102/;');
    end;

    [Test]
    procedure List_BadRow_ElemRaises_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC List";
    begin
        Initialize(First, Other);
        Commit(); // what asserterror rolls back to
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('bad');
        Log.Add('BadRow ' + Log.Db());
        asserterror P.ElemCode.SetValue('XY'); Log.Add(GetLastErrorText());
        Log.Add('ElemRaises ' + Log.Db());
        P.Close();
        Check('BadRow db 10000:43/ 20000:44/;pM 10000:43/bad x=10000:43/;tM 10000:43/bad x=10000:43/;pM 10000:102/bad x=10000:43/;tM 10000:102/bad x=10000:43/;Validation error for Field: ,  Message = ''bad row'';ElemRaises db 10000:43/ 20000:44/;end db 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure PlainList_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainList_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure PlainList_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainList_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainList_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainList_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainList_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainList_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainList_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Landing_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_RowField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Card_RowField_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Card_RowField_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;look db 10000:102/typed 20000:44/;NextVariable db 10000:102/typed 20000:44/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_GoToKey_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.GoToKey('D', 20000)));
        Log.Add('GoToKey ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;GoToKey db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_Last_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Last()));
        Log.Add('Last ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Last db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;First db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_Previous_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Previous()));
        Log.Add('Previous ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;No;Previous db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_First_Read_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        Log.Add('shown ' + P.ElemCode.Value() + '/' + P.PlainCode.Value() + '/' + P.Txt.Value());
        Log.Add('Read ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;First db 10000:102/ 20000:44/;shown 102//;Read db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_First_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;First db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_First_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;First db 10000:102/ 20000:44/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_First_RowField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;First db 10000:102/ 20000:44/;RowField db 10000:102/ 20000:44/;pM 10000:102/typed x=10000:102/;tM 10000:102/typed x=10000:102/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_First_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;First db 10000:102/ 20000:44/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_SaveElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemSave.SetValue('V');
        Log.Add('SaveElem ' + Log.Db());
        P.Close();
        Check('pM 10000:20/ x=10000:43/;tM 10000:20/ x=10000:43/;SaveElem db 10000:20/ 20000:44/;end db 10000:20/ 20000:44/;');
    end;

    [Test]
    procedure Card_UpdateElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemUpdate.SetValue('U');
        Log.Add('UpdateElem ' + Log.Db());
        P.Close();
        Check('pM 10000:21/ x=10000:43/;tM 10000:21/ x=10000:43/;UpdateElem db 10000:21/ 20000:44/;end db 10000:21/ 20000:44/;');
    end;

    [Test]
    procedure Card_ModifyElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemModify.SetValue('M');
        Log.Add('ModifyElem ' + Log.Db());
        P.Close();
        Check('ModifyElem db 10000:22/ 20000:44/;pM 10000:22/ x=10000:22/;tM 10000:22/ x=10000:22/;end db 10000:22/ 20000:44/;');
    end;

    [Test]
    procedure Card_QuietElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemQuiet.SetValue('Q');
        Log.Add('QuietElem ' + Log.Db());
        P.Close();
        Check('quiet;QuietElem db 10000:43/ 20000:44/;end db 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure Card_New_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.New();
        Log.Add('New ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('New db 10000:43/ 20000:44/;Elem db 0:0/ 10000:43/ 20000:44/;pM 0:102/ x=0:0/;tM 0:102/ x=0:0/;end db 0:102/ 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure Card_New_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.New();
        Log.Add('New ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('New db 10000:43/ 20000:44/;RowField db 0:0/ 10000:43/ 20000:44/;pM 0:0/typed x=0:0/;tM 0:0/typed x=0:0/;Elem db 0:0/typed 10000:43/ 20000:44/;pM 0:102/typed x=0:0/typed;tM 0:102/typed x=0:0/typed;end db 0:102/typed 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_Text_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemText.SetValue('XY');
        Log.Add('Text ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Text db 10000:102/ 20000:44/;pM 10000:11/ x=10000:102/;tM 10000:11/ x=10000:102/;end db 10000:11/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure Card_Elem_Filter_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Filter.SetFilter(LineNo, '20000');
        Log.Add('Filter ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Filter db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Text_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemText.SetValue('XY');
        Log.Add('Text ' + Log.Db());
        P.Close();
        Check('Text db 10000:43/ 20000:44/;pM 10000:11/ x=10000:43/;tM 10000:11/ x=10000:43/;end db 10000:11/ 20000:44/;');
    end;

    [Test]
    procedure Card_Decimal_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemDecimal.SetValue(2.5);
        Log.Add('Decimal ' + Log.Db());
        P.Close();
        Check('Decimal db 10000:43/ 20000:44/;pM 10000:12/ x=10000:43/;tM 10000:12/ x=10000:43/;end db 10000:12/ 20000:44/;');
    end;

    [Test]
    procedure Card_Integer_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemInteger.SetValue(5);
        Log.Add('Integer ' + Log.Db());
        P.Close();
        Check('Integer db 10000:43/ 20000:44/;pM 10000:13/ x=10000:43/;tM 10000:13/ x=10000:43/;end db 10000:13/ 20000:44/;');
    end;

    [Test]
    procedure Card_Boolean_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemBoolean.SetValue(true);
        Log.Add('Boolean ' + Log.Db());
        P.Close();
        Check('Boolean db 10000:43/ 20000:44/;pM 10000:14/ x=10000:43/;tM 10000:14/ x=10000:43/;end db 10000:14/ 20000:44/;');
    end;

    [Test]
    procedure Card_Date_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemDate.SetValue(DMY2Date(2, 1, 2026));
        Log.Add('Date ' + Log.Db());
        P.Close();
        Check('Date db 10000:43/ 20000:44/;pM 10000:15/ x=10000:43/;tM 10000:15/ x=10000:43/;end db 10000:15/ 20000:44/;');
    end;

    [Test]
    procedure Card_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Card_Plain_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainCard_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainCard_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure PlainCard_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainCard_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainCard_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainCard_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainCard_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;First db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainCard_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Landing_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_RowField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_RowField_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_RowField_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;look db 10000:102/typed 20000:44/;NextVariable db 10000:102/typed 20000:44/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_GoToKey_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.GoToKey('D', 20000)));
        Log.Add('GoToKey ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;GoToKey db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_Last_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Last()));
        Log.Add('Last ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Last db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_Previous_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Previous()));
        Log.Add('Previous ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;No;Previous db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_First_Read_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        Log.Add('shown ' + P.ElemCode.Value() + '/' + P.PlainCode.Value() + '/' + P.Txt.Value());
        Log.Add('Read ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;shown XY//;Read db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_First_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_First_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_First_RowField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_First_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_SaveElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemSave.SetValue('V');
        Log.Add('SaveElem ' + Log.Db());
        P.Close();
        Check('pM 10000:20/ x=10000:43/;tM 10000:20/ x=10000:43/;SaveElem db 10000:20/ 20000:44/;end db 10000:20/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_UpdateElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemUpdate.SetValue('U');
        Log.Add('UpdateElem ' + Log.Db());
        P.Close();
        Check('pM 10000:21/ x=10000:43/;tM 10000:21/ x=10000:43/;UpdateElem db 10000:21/ 20000:44/;end db 10000:21/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_ModifyElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemModify.SetValue('M');
        Log.Add('ModifyElem ' + Log.Db());
        P.Close();
        Check('ModifyElem db 10000:22/ 20000:44/;pM 10000:22/ x=10000:22/;tM 10000:22/ x=10000:22/;end db 10000:22/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_QuietElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemQuiet.SetValue('Q');
        Log.Add('QuietElem ' + Log.Db());
        P.Close();
        Check('quiet;QuietElem db 10000:43/ 20000:44/;end db 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_New_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.New();
        Log.Add('New ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('New db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;end db 0:102/ 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_New_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.New();
        Log.Add('New ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('New db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;Elem db 0:0/typed 10000:43/ 20000:44/;pM 0:102/typed x=0:0/typed;tM 0:102/typed x=0:0/typed;end db 0:102/typed 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_Text_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemText.SetValue('XY');
        Log.Add('Text ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Text db 10000:102/ 20000:44/;pM 10000:11/ x=10000:102/;tM 10000:11/ x=10000:102/;end db 10000:11/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_Filter_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Filter.SetFilter(LineNo, '20000');
        Log.Add('Filter ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Filter db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HeaderWorksheet_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Header Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ExtendedList_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Extended List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ExtendedList_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Extended List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure ExtendedList_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Extended List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ExtendedList_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Extended List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ExtendedList_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Extended List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ExtendedList_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Extended List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ExtendedList_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Extended List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ExtendedList_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Extended List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainLines_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainLines_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure PlainLines_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainLines_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainLines_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainLines_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainLines_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Landing_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_RowField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_RowField_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_RowField_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_GoToKey_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.GoToKey('D', 20000)));
        Log.Add('GoToKey ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;GoToKey db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_Last_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Last()));
        Log.Add('Last ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Last db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_Previous_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Previous()));
        Log.Add('Previous ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;No;Previous db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_First_Read_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        Log.Add('shown ' + P.ElemCode.Value() + '/' + P.PlainCode.Value() + '/' + P.Txt.Value());
        Log.Add('Read ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;shown XY//;Read db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_First_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_First_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_First_RowField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_First_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_SaveElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemSave.SetValue('V');
        Log.Add('SaveElem ' + Log.Db());
        P.Close();
        Check('pM 10000:20/ x=10000:43/;tM 10000:20/ x=10000:43/;SaveElem db 10000:20/ 20000:44/;end db 10000:20/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_UpdateElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemUpdate.SetValue('U');
        Log.Add('UpdateElem ' + Log.Db());
        P.Close();
        Check('pM 10000:21/ x=10000:43/;tM 10000:21/ x=10000:43/;UpdateElem db 10000:21/ 20000:44/;end db 10000:21/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_ModifyElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemModify.SetValue('M');
        Log.Add('ModifyElem ' + Log.Db());
        P.Close();
        Check('ModifyElem db 10000:22/ 20000:44/;pM 10000:22/ x=10000:22/;tM 10000:22/ x=10000:22/;end db 10000:22/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_QuietElem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemQuiet.SetValue('Q');
        Log.Add('QuietElem ' + Log.Db());
        P.Close();
        Check('quiet;QuietElem db 10000:43/ 20000:44/;end db 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_New_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.New();
        Log.Add('New ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('New db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;end db 15000:102/ 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_New_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.New();
        Log.Add('New ' + Log.Db());
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('New db 10000:43/ 20000:44/;RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;end db 15000:102/typed 10000:43/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_Text_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemText.SetValue('XY');
        Log.Add('Text ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Text db 10000:43/ 20000:44/;pM 10000:11/ x=10000:43/;tM 10000:11/ x=10000:43/;end db 10000:11/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_Filter_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Filter.SetFilter(LineNo, '20000');
        Log.Add('Filter ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Filter db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedWorksheet_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedList_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedList_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure DelayedList_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedList_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedList_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedList_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedList_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure DelayedList_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Delayed List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure OnlyDelayedLines_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Only Delayed Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure OnlyDelayedLines_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Only Delayed Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure OnlyDelayedLines_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Only Delayed Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure OnlyDelayedLines_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Only Delayed Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure OnlyDelayedLines_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Only Delayed Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure OnlyDelayedLines_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Only Delayed Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure OnlyDelayedLines_Elem_OK()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Only Delayed Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.OK().Invoke();
        Log.Add('OK ' + Log.Db());
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;OK db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullLines_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullLines_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullLines_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure FullLines_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullLines_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullLines_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullLines_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullLines_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullLines_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure FullLines_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadLines_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadLines_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadLines_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure NoReadLines_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadLines_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadLines_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadLines_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadLines_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadLines_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:102/;tM 20000:102/ x=20000:102/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure NoReadLines_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadPlainLines_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadPlainLines_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadPlainLines_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure NoReadPlainLines_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadPlainLines_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadPlainLines_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadPlainLines_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadPlainLines_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadPlainLines_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:102/;tM 20000:102/ x=20000:102/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure NoReadPlainLines_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Plain Lines";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:102/;tM 10000:102/ x=10000:102/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullList_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullList_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullList_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure FullList_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullList_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullList_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullList_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullList_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullList_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullList_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure FullList_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullCard_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullCard_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullCard_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure FullCard_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullCard_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullCard_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullCard_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullCard_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;First db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullCard_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullCard_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure FullCard_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullWorksheet_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullWorksheet_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullWorksheet_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure FullWorksheet_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullWorksheet_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullWorksheet_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullWorksheet_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullWorksheet_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullWorksheet_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullWorksheet_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure FullWorksheet_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Worksheet";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadHeader_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Header";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadHeader_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Header";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadHeader_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Header";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure NoReadHeader_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Header";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadHeader_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Header";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadHeader_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Header";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadHeader_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Header";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadHeader_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Header";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadHeader_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Header";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure NoReadHeader_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Header";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure NoReadHeader_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC No Read Header";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ViewList_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC View List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ViewList_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC View List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ViewList_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC View List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure ViewList_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC View List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ViewList_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC View List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ViewList_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC View List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ViewList_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC View List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ViewList_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC View List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ViewList_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC View List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure ViewList_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC View List";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.GoToRecord(First);
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Next()));
        Log.Add('Next ' + Log.Db());
        P.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure Document_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Lines.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Lines.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_HostAction_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.HostPeek.Invoke();
        Log.Add('HostAction ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host act db 10000:102/ 20000:44/;HostAction db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_HostField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Note.SetValue('note');
        Log.Add('HostField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;HostField db 10000:102/ 20000:44/;hM note;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_HostField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Note.SetValue('note');
        Log.Add('HostField ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('HostField db 10000:43/ 20000:44/;hM note;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_Text_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.ElemText.SetValue('XY');
        Log.Add('Text ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Text db 10000:43/ 20000:44/;pM 10000:11/ x=10000:43/;tM 10000:11/ x=10000:43/;end db 10000:11/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Lines.Next()));
        Log.Add('Next ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure Document_Elem_Filter_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.Filter.SetFilter(LineNo, '20000');
        Log.Add('Filter ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Filter db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_HostFirst_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.First()));
        Log.Add('HostFirst ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;host Yes;HostFirst db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Plain_HostFirst_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add('host ' + Format(P.First()));
        Log.Add('HostFirst ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;host Yes;HostFirst db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_HostNext_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.Next()));
        Log.Add('HostNext ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostNext db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Plain_HostNext_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add('host ' + Format(P.Next()));
        Log.Add('HostNext ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostNext db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_HostPrevious_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.Previous()));
        Log.Add('HostPrevious ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;host No;HostPrevious db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Plain_HostPrevious_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add('host ' + Format(P.Previous()));
        Log.Add('HostPrevious ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;host No;HostPrevious db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_HostLast_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.Last()));
        Log.Add('HostLast ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostLast db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Plain_HostLast_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add('host ' + Format(P.Last()));
        Log.Add('HostLast ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostLast db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_HostSameRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Head1);
        Log.Add('HostSameRow ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;HostSameRow db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Plain_HostSameRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.GoToRecord(Head1);
        Log.Add('HostSameRow ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;HostSameRow db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Elem_HostOtherRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Head2);
        Log.Add('HostOtherRow ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;HostOtherRow db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure Document_Plain_HostOtherRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.GoToRecord(Head2);
        Log.Add('HostOtherRow ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;HostOtherRow db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Lines.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Lines.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_HostAction_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.HostPeek.Invoke();
        Log.Add('HostAction ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host act db 10000:102/ 20000:44/;HostAction db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_HostField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Note.SetValue('note');
        Log.Add('HostField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;HostField db 10000:102/ 20000:44/;hM note;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_HostField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Note.SetValue('note');
        Log.Add('HostField ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('HostField db 10000:43/ 20000:44/;hM note;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_Text_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.ElemText.SetValue('XY');
        Log.Add('Text ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Text db 10000:43/ 20000:44/;pM 10000:11/ x=10000:43/;tM 10000:11/ x=10000:43/;end db 10000:11/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Lines.Next()));
        Log.Add('Next ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure HostCard_Elem_Filter_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.Filter.SetFilter(LineNo, '20000');
        Log.Add('Filter ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Filter db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_HostFirst_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.First()));
        Log.Add('HostFirst ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;host Yes;HostFirst db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Plain_HostFirst_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add('host ' + Format(P.First()));
        Log.Add('HostFirst ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;host Yes;HostFirst db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_HostNext_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.Next()));
        Log.Add('HostNext ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostNext db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Plain_HostNext_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add('host ' + Format(P.Next()));
        Log.Add('HostNext ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostNext db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_HostPrevious_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.Previous()));
        Log.Add('HostPrevious ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;host No;HostPrevious db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Plain_HostPrevious_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add('host ' + Format(P.Previous()));
        Log.Add('HostPrevious ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;host No;HostPrevious db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_HostLast_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.Last()));
        Log.Add('HostLast ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostLast db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Plain_HostLast_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add('host ' + Format(P.Last()));
        Log.Add('HostLast ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostLast db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_HostSameRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Head1);
        Log.Add('HostSameRow ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;HostSameRow db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Plain_HostSameRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.GoToRecord(Head1);
        Log.Add('HostSameRow ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;HostSameRow db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Elem_HostOtherRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Head2);
        Log.Add('HostOtherRow ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;HostOtherRow db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure HostCard_Plain_HostOtherRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Host Card";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.GoToRecord(Head2);
        Log.Add('HostOtherRow ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;HostOtherRow db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;pM 10000:43/typed x=10000:43/;tM 10000:43/typed x=10000:43/;Elem db 10000:43/typed 20000:44/;pM 10000:102/typed x=10000:43/typed;tM 10000:102/typed x=10000:43/typed;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;look db 10000:102/ 20000:44/;NextVariable db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Lines.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_GoToRecord_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.GoToRecord(Other);
        Log.Add('GoToRecord ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;GoToRecord db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Lines.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_Action_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.Peek.Invoke();
        Log.Add('Action ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;act db 10000:102/ 20000:44/;Action db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_HostAction_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.HostPeek.Invoke();
        Log.Add('HostAction ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host act db 10000:102/ 20000:44/;HostAction db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_HostField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Note.SetValue('note');
        Log.Add('HostField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;HostField db 10000:102/ 20000:44/;hM note;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_HostField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Note.SetValue('note');
        Log.Add('HostField ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('HostField db 10000:43/ 20000:44/;hM note;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_Text_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.ElemText.SetValue('XY');
        Log.Add('Text ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Text db 10000:102/ 20000:44/;pM 10000:11/ x=10000:102/;tM 10000:11/ x=10000:102/;end db 10000:11/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Lines.Next()));
        Log.Add('Next ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure PlainDocument_Elem_Filter_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.Filter.SetFilter(LineNo, '20000');
        Log.Add('Filter ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Filter db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_New_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.New();
        Log.Add('New ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;New db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_HostFirst_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.First()));
        Log.Add('HostFirst ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;host Yes;HostFirst db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Plain_HostFirst_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add('host ' + Format(P.First()));
        Log.Add('HostFirst ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;host Yes;HostFirst db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_HostNext_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.Next()));
        Log.Add('HostNext ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostNext db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Plain_HostNext_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add('host ' + Format(P.Next()));
        Log.Add('HostNext ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostNext db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_HostPrevious_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.Previous()));
        Log.Add('HostPrevious ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;host No;HostPrevious db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Plain_HostPrevious_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add('host ' + Format(P.Previous()));
        Log.Add('HostPrevious ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;host No;HostPrevious db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_HostLast_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.Last()));
        Log.Add('HostLast ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostLast db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Plain_HostLast_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        Log.Add('host ' + Format(P.Last()));
        Log.Add('HostLast ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostLast db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_HostSameRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Head1);
        Log.Add('HostSameRow ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;HostSameRow db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Plain_HostSameRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.GoToRecord(Head1);
        Log.Add('HostSameRow ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;HostSameRow db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Elem_HostOtherRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Head2);
        Log.Add('HostOtherRow ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;HostOtherRow db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure PlainDocument_Plain_HostOtherRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Plain Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.GoToRecord(Head2);
        Log.Add('HostOtherRow ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;HostOtherRow db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullDocument_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullDocument_Plain_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.PlainCode.SetValue('XY');
        Log.Add('Plain ' + Log.Db());
        P.Close();
        Check('Plain db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullDocument_RowField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.Txt.SetValue('typed');
        Log.Add('RowField ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('RowField db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/typed x=10000:43/;tM 10000:102/typed x=10000:43/;end db 10000:102/typed 20000:44/;');
    end;

    [Test]
    procedure FullDocument_Elem_NextVariable_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.Look.SetValue(true);
        Log.Add('NextVariable ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;look db 10000:43/ 20000:44/;NextVariable db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullDocument_Elem_Next_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Lines.Next()));
        Log.Add('Next ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullDocument_Elem_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullDocument_Elem_First_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Lines.First()));
        Log.Add('First ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;Yes;First db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullDocument_Elem_HostAction_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.HostPeek.Invoke();
        Log.Add('HostAction ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host act db 10000:102/ 20000:44/;HostAction db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullDocument_Elem_HostField_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Note.SetValue('note');
        Log.Add('HostField ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;HostField db 10000:102/ 20000:44/;hM note;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullDocument_HostField_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Note.SetValue('note');
        Log.Add('HostField ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('HostField db 10000:43/ 20000:44/;hM note;Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullDocument_Elem_Next_Elem_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add(Format(P.Lines.Next()));
        Log.Add('Next ' + Log.Db());
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;Yes;Next db 10000:102/ 20000:44/;Elem db 10000:102/ 20000:44/;pM 20000:102/ x=20000:44/;tM 20000:102/ x=20000:44/;end db 10000:102/ 20000:102/;');
    end;

    [Test]
    procedure FullDocument_Elem_HostNext_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.Next()));
        Log.Add('HostNext ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;host Yes;HostNext db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullDocument_Elem_HostOtherRow_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
        Head1: Record "LT AEC Head";
        Head2: Record "LT AEC Head";
    begin
        Initialize(First, Other);
        Head1.Get('D');
        Head2.Doc := 'E';
        Head2.Insert();
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        P.GoToRecord(Head2);
        Log.Add('HostOtherRow ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;HostOtherRow db 10000:102/ 20000:44/;end db 10000:102/ 20000:44/;');
    end;

    [Test]
    procedure FullDocument_Elem_HostFirst_Close()
    var
        First: Record "LT AEC Line";
        Other: Record "LT AEC Line";
        P: TestPage "LT AEC Full Document";
    begin
        Initialize(First, Other);
        P.OpenEdit();
        P.Lines.GoToRecord(First);
        P.Lines.ElemCode.SetValue('XY');
        Log.Add('Elem ' + Log.Db());
        Log.Add('host ' + Format(P.First()));
        Log.Add('HostFirst ' + Log.Db());
        P.Close();
        Check('Elem db 10000:43/ 20000:44/;host Yes;HostFirst db 10000:43/ 20000:44/;pM 10000:102/ x=10000:43/;tM 10000:102/ x=10000:43/;end db 10000:102/ 20000:44/;');
    end;
}
