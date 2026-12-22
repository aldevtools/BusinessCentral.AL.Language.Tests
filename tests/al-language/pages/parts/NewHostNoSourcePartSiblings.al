// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SH Trace (codeunit 53001)
// local object: the host table's OnInsert and OnModify and the host pages' parts are under test (table 83633, log
//   codeunit 53001, pages 83327-83343, 83347-83359, 83540-83544, 83635 and 83636, test codeunit 83346; the parts of NewHostNoSourcePart.al and
//   NewHostNoSourcePartFields.al).
// Probe: round 2 of corpus PR 2162 (NewHostNoSourcePart.al measures TwoParts_*: a ListPlus host on the row OpenNew
//   opened with the line part next to one part without a SourceTable), asked by the eighth review of al-runner PR 10508:
//   - LinesInfo_*, LinesEmpty_*: the line part in the content next to the CardPart "LT NNS Info" or the control-less
//     ListPart "LT NNS Empty", in the content or the FactBoxes of a ListPlus, a Card and a Document host, on the row
//     OpenNew opened and on a row New() started after OpenNew, OpenEdit or OpenView (with a stored host and on an empty
//     table); the first call is Visible() of the part without a SourceTable;
//   - Multi_*: on a ListPlus host on the row OpenNew opened, Visible() of each part in the order the name gives: two and
//     three parts without a SourceTable and no line part; the line part next to two and three of them; the line part
//     next to a CardPart with two or ten Text fields, or with an Integer, a Boolean and a Date field.
//   Asserted per cell: each call's answer, the log and the host rows right after it, and again after Close. Measured in
//   round 3 (run 48813189968), the same on 27.5, 28.5 and 29.0:
//   - LinesInfo_*, LinesEmpty_*: Visible() of the part without a SourceTable answers true and inserts nothing; Close runs
//     and stores nothing;
//   - Multi_*: the line part's first Visible() inserts the host (`[H.OnInsert:/;]`, the row `/`) next to one, two or three
//     parts without a SourceTable, whichever was read before it; those parts' Visible() runs nothing; two or three of them
//     without the line part insert nothing.
// Result: asserted; the values of run 48813189968, the same on 27.5, 28.5 and 29.0 (no call raised an error).
// Probe: round 6, asked by the tenth review of al-runner PR 10508 (the bounds measured together, and the line part's place
//   in the layout): Multi_LinesThreeTen_*, Multi_ThreeTenLines_*: the line part next to three CardParts with ten Text
//   fields each, declared before them and after them; Multi_TypedMix_*: the CardPart with an Integer, a Boolean and a Date
//   field declared before the line part, and the ten- and two-field CardParts after it; Multi_Typed3Lines_*: one typed
//   CardPart before the line part and two after it. Each is read line part first and line part last.
// Result (round 6): asserted with the values round 3 measured one sibling count and one field bound at a time (the line
//   part's first Visible() inserts the host; the other parts' Visible() runs nothing); run 48849077633 measured them
//   green on 27.5, 28.5 and 29.0.
// Probe: round 7, asked by the eleventh review of al-runner PR 10508: Multi_LinesMixTen_*, Multi_MixTenLines_*: the line
//   part next to three CardParts "LT NNC Info Mixed Ten" whose ten fields mix Text, Integer, Boolean and Date, declared
//   before them and after them, read line part first and last.
// Result (round 7): asserted with the values of round 6; run 48862189234 measured them green on 27.5, 28.5 and 29.0.
// Probe: round 8, asked by the twelfth review of al-runner PR 10508 (a count is not a shape: measure past the earlier
//   sizes, and the sibling shapes the earlier rounds left out): on a ListPlus host on the row OpenNew opened, the line
//   part next to four, five and twelve CardParts "LT NNS Info" (Multi_LinesFour_*, Multi_LinesFive_*, Multi_LinesTwelve_*),
//   next to a CardPart with eleven and with twenty-five Text fields (Multi_LinesEleven_*, Multi_LinesF25_*), next to a
//   second line part and "LT NNS Info" (Multi_LinesMix_*), next to a CardPart with a Decimal field (Multi_LinesDecimal_*),
//   and next to "LT NNS Info" in the FactBoxes (Multi_LinesFB_*); each read line part first and line part last.
// Result (round 8): asserted with the values of the earlier rounds (the first Visible() of a line part inserts the host,
//   every other Visible() runs nothing); run 48868793618 measured them green on 27.5, 28.5 and 29.0.
// Skipped: a part without a SourceTable on a host without one; a field-linked part (PartLineBeforeHostKey.al).
// BC versions: 27-29

table 83633 "LT NNC Sibling Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.OnInsert:' + "No." + '/' + Name);
    end;

    trigger OnModify()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.OnModify:' + "No." + '/' + Name);
    end;
}

page 83635 "LT NNC LInfo ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83327 "LT NNC LInfo Card"
{
    PageType = Card;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83328 "LT NNC LInfo Document"
{
    PageType = Document;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83329 "LT NNC LInfo FactBox ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83330 "LT NNC LInfo FactBox Card"
{
    PageType = Card;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83331 "LT NNC LInfo FactBox Document"
{
    PageType = Document;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83636 "LT NNC LEmpty ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83332 "LT NNC LEmpty Card"
{
    PageType = Card;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83333 "LT NNC LEmpty Document"
{
    PageType = Document;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83334 "LT NNC LEmpty FactBox ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83335 "LT NNC LEmpty FactBox Card"
{
    PageType = Card;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83336 "LT NNC LEmpty FactBox Document"
{
    PageType = Document;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83337 "LT NNC Info Empty ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Info; "LT NNS Info") { ApplicationArea = All; }
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83338 "LT NNC Three ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Info; "LT NNS Info") { ApplicationArea = All; }
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
            part(Two; "LT NNC Info Two") { ApplicationArea = All; }
        }
    }
}

page 83339 "LT NNC LinesInfoEmpty ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Info; "LT NNS Info") { ApplicationArea = All; }
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
        }
    }
}

page 83340 "LT NNC Lines Three ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Info; "LT NNS Info") { ApplicationArea = All; }
            part(Empty; "LT NNS Empty") { ApplicationArea = All; }
            part(Two; "LT NNC Info Two") { ApplicationArea = All; }
        }
    }
}

page 83341 "LT NNC Lines Two ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Two; "LT NNC Info Two") { ApplicationArea = All; }
        }
    }
}

page 83342 "LT NNC Lines Ten ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Ten; "LT NNC Info Ten") { ApplicationArea = All; }
        }
    }
}

page 83343 "LT NNC Lines Typed ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Typed; "LT NNC Info Typed") { ApplicationArea = All; }
        }
    }
}

page 83347 "LT NNC Lines ThreeTen ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(TenA; "LT NNC Info Ten") { ApplicationArea = All; }
            part(TenB; "LT NNC Info Ten") { ApplicationArea = All; }
            part(TenC; "LT NNC Info Ten") { ApplicationArea = All; }
        }
    }
}

page 83348 "LT NNC ThreeTen Lines ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(TenA; "LT NNC Info Ten") { ApplicationArea = All; }
            part(TenB; "LT NNC Info Ten") { ApplicationArea = All; }
            part(TenC; "LT NNC Info Ten") { ApplicationArea = All; }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
        }
    }
}

page 83349 "LT NNC Typed Mix ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Typed; "LT NNC Info Typed") { ApplicationArea = All; }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Ten; "LT NNC Info Ten") { ApplicationArea = All; }
            part(Two; "LT NNC Info Two") { ApplicationArea = All; }
        }
    }
}

page 83350 "LT NNC Typed3 Lines ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(TypedA; "LT NNC Info Typed") { ApplicationArea = All; }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(TypedB; "LT NNC Info Typed") { ApplicationArea = All; }
            part(TypedC; "LT NNC Info Typed") { ApplicationArea = All; }
        }
    }
}

page 83351 "LT NNC Info Mixed Ten"
{
    PageType = CardPart;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Note1; Note1Value) { ApplicationArea = All; }
            field(Note2; Note2Value) { ApplicationArea = All; }
            field(Note3; Note3Value) { ApplicationArea = All; }
            field(Note4; Note4Value) { ApplicationArea = All; }
            field(Qty1; Qty1Value) { ApplicationArea = All; }
            field(Qty2; Qty2Value) { ApplicationArea = All; }
            field(Flag1; Flag1Value) { ApplicationArea = All; }
            field(Flag2; Flag2Value) { ApplicationArea = All; }
            field(Day1; Day1Value) { ApplicationArea = All; }
            field(Day2; Day2Value) { ApplicationArea = All; }
        }
    }

    var
        Note1Value: Text[30];
        Note2Value: Text[30];
        Note3Value: Text[30];
        Note4Value: Text[30];
        Qty1Value: Integer;
        Qty2Value: Integer;
        Flag1Value: Boolean;
        Flag2Value: Boolean;
        Day1Value: Date;
        Day2Value: Date;
}

page 83352 "LT NNC Lines MixTen ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(MixA; "LT NNC Info Mixed Ten") { ApplicationArea = All; }
            part(MixB; "LT NNC Info Mixed Ten") { ApplicationArea = All; }
            part(MixC; "LT NNC Info Mixed Ten") { ApplicationArea = All; }
        }
    }
}

page 83353 "LT NNC MixTen Lines ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(MixA; "LT NNC Info Mixed Ten") { ApplicationArea = All; }
            part(MixB; "LT NNC Info Mixed Ten") { ApplicationArea = All; }
            part(MixC; "LT NNC Info Mixed Ten") { ApplicationArea = All; }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
        }
    }
}

page 83354 "LT NNC Info Eleven"
{
    PageType = CardPart;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Note1; Note1Value) { ApplicationArea = All; }
            field(Note2; Note2Value) { ApplicationArea = All; }
            field(Note3; Note3Value) { ApplicationArea = All; }
            field(Note4; Note4Value) { ApplicationArea = All; }
            field(Note5; Note5Value) { ApplicationArea = All; }
            field(Note6; Note6Value) { ApplicationArea = All; }
            field(Note7; Note7Value) { ApplicationArea = All; }
            field(Note8; Note8Value) { ApplicationArea = All; }
            field(Note9; Note9Value) { ApplicationArea = All; }
            field(Note10; Note10Value) { ApplicationArea = All; }
            field(Note11; Note11Value) { ApplicationArea = All; }
        }
    }

    var
        Note1Value: Text[30];
        Note2Value: Text[30];
        Note3Value: Text[30];
        Note4Value: Text[30];
        Note5Value: Text[30];
        Note6Value: Text[30];
        Note7Value: Text[30];
        Note8Value: Text[30];
        Note9Value: Text[30];
        Note10Value: Text[30];
        Note11Value: Text[30];
}

page 83355 "LT NNC Info TwentyFive"
{
    PageType = CardPart;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Note1; Note1Value) { ApplicationArea = All; }
            field(Note2; Note2Value) { ApplicationArea = All; }
            field(Note3; Note3Value) { ApplicationArea = All; }
            field(Note4; Note4Value) { ApplicationArea = All; }
            field(Note5; Note5Value) { ApplicationArea = All; }
            field(Note6; Note6Value) { ApplicationArea = All; }
            field(Note7; Note7Value) { ApplicationArea = All; }
            field(Note8; Note8Value) { ApplicationArea = All; }
            field(Note9; Note9Value) { ApplicationArea = All; }
            field(Note10; Note10Value) { ApplicationArea = All; }
            field(Note11; Note11Value) { ApplicationArea = All; }
            field(Note12; Note12Value) { ApplicationArea = All; }
            field(Note13; Note13Value) { ApplicationArea = All; }
            field(Note14; Note14Value) { ApplicationArea = All; }
            field(Note15; Note15Value) { ApplicationArea = All; }
            field(Note16; Note16Value) { ApplicationArea = All; }
            field(Note17; Note17Value) { ApplicationArea = All; }
            field(Note18; Note18Value) { ApplicationArea = All; }
            field(Note19; Note19Value) { ApplicationArea = All; }
            field(Note20; Note20Value) { ApplicationArea = All; }
            field(Note21; Note21Value) { ApplicationArea = All; }
            field(Note22; Note22Value) { ApplicationArea = All; }
            field(Note23; Note23Value) { ApplicationArea = All; }
            field(Note24; Note24Value) { ApplicationArea = All; }
            field(Note25; Note25Value) { ApplicationArea = All; }
        }
    }

    var
        Note1Value: Text[30];
        Note2Value: Text[30];
        Note3Value: Text[30];
        Note4Value: Text[30];
        Note5Value: Text[30];
        Note6Value: Text[30];
        Note7Value: Text[30];
        Note8Value: Text[30];
        Note9Value: Text[30];
        Note10Value: Text[30];
        Note11Value: Text[30];
        Note12Value: Text[30];
        Note13Value: Text[30];
        Note14Value: Text[30];
        Note15Value: Text[30];
        Note16Value: Text[30];
        Note17Value: Text[30];
        Note18Value: Text[30];
        Note19Value: Text[30];
        Note20Value: Text[30];
        Note21Value: Text[30];
        Note22Value: Text[30];
        Note23Value: Text[30];
        Note24Value: Text[30];
        Note25Value: Text[30];
}

page 83356 "LT NNC Info Decimal"
{
    PageType = CardPart;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Amount; AmountValue) { ApplicationArea = All; }
        }
    }

    var
        AmountValue: Decimal;
}

page 83357 "LT NNC Lines Four ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(InfoA; "LT NNS Info") { ApplicationArea = All; }
            part(InfoB; "LT NNS Info") { ApplicationArea = All; }
            part(InfoC; "LT NNS Info") { ApplicationArea = All; }
            part(InfoD; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83358 "LT NNC Lines Five ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(InfoA; "LT NNS Info") { ApplicationArea = All; }
            part(InfoB; "LT NNS Info") { ApplicationArea = All; }
            part(InfoC; "LT NNS Info") { ApplicationArea = All; }
            part(InfoD; "LT NNS Info") { ApplicationArea = All; }
            part(InfoE; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83359 "LT NNC Lines Twelve ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(InfoA; "LT NNS Info") { ApplicationArea = All; }
            part(InfoB; "LT NNS Info") { ApplicationArea = All; }
            part(InfoC; "LT NNS Info") { ApplicationArea = All; }
            part(InfoD; "LT NNS Info") { ApplicationArea = All; }
            part(InfoE; "LT NNS Info") { ApplicationArea = All; }
            part(InfoF; "LT NNS Info") { ApplicationArea = All; }
            part(InfoG; "LT NNS Info") { ApplicationArea = All; }
            part(InfoH; "LT NNS Info") { ApplicationArea = All; }
            part(InfoI; "LT NNS Info") { ApplicationArea = All; }
            part(InfoJ; "LT NNS Info") { ApplicationArea = All; }
            part(InfoK; "LT NNS Info") { ApplicationArea = All; }
            part(InfoL; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83540 "LT NNC Lines Eleven ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Eleven; "LT NNC Info Eleven") { ApplicationArea = All; }
        }
    }
}

page 83541 "LT NNC Lines F25 ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(TwentyFive; "LT NNC Info TwentyFive") { ApplicationArea = All; }
        }
    }
}

page 83542 "LT NNC Lines Mix ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Lines2; "LT NNS Lines") { ApplicationArea = All; }
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

page 83543 "LT NNC Lines Decimal ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
            part(Amount; "LT NNC Info Decimal") { ApplicationArea = All; }
        }
    }
}

page 83544 "LT NNC Lines FB ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NNC Sibling Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "LT NNS Lines") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Info; "LT NNS Info") { ApplicationArea = All; }
        }
    }
}

codeunit 83346 "LT NNC Sibling Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";

    local procedure Initialize()
    var
        Host: Record "LT NNC Sibling Host";
        Line: Record "LT NNS Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Log.Take();
        Clear(Observer);
    end;

    local procedure AddHost()
    var
        Host: Record "LT NNC Sibling Host";
    begin
        Host."No." := 'H1';
        Host.Name := 'Stored';
        Host.Insert();
        Log.Take();
    end;

    local procedure Rows(): Text
    var
        Host: Record "LT NNC Sibling Host";
        Result: Text;
    begin
        Result := Format(Host.Count());
        if Host.FindSet() then
            repeat
                Result += '|' + Host."No." + '/' + Host.Name;
            until Host.Next() = 0;
        exit(Result);
    end;

    local procedure Answer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    // What the call did: its answer, then the log and the host rows right after it.
    local procedure AfterRead(Name: Text; Value: Text)
    begin
        Observer.Observe(Name, Value);
        Observer.Observe(Name + '_log', '[' + Log.Take() + ']');
        Observer.Observe(Name + '_rows', Rows());
    end;

    // What Close did: the log and the host rows after it.
    local procedure AfterClose()
    begin
        Observer.Observe('close_log', '[' + Log.Take() + ']');
        Observer.Observe('close_rows', Rows());
    end;

    // Opens "LT NNC LInfo ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenLICL(var P: TestPage "LT NNC LInfo ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LInfo ListPlus".
    local procedure ReadLICL(var P: TestPage "LT NNC LInfo ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC LInfo Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenLICC(var P: TestPage "LT NNC LInfo Card"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LInfo Card".
    local procedure ReadLICC(var P: TestPage "LT NNC LInfo Card"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC LInfo Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenLICD(var P: TestPage "LT NNC LInfo Document"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LInfo Document".
    local procedure ReadLICD(var P: TestPage "LT NNC LInfo Document"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC LInfo FactBox ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenLIFL(var P: TestPage "LT NNC LInfo FactBox ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LInfo FactBox ListPlus".
    local procedure ReadLIFL(var P: TestPage "LT NNC LInfo FactBox ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC LInfo FactBox Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenLIFC(var P: TestPage "LT NNC LInfo FactBox Card"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LInfo FactBox Card".
    local procedure ReadLIFC(var P: TestPage "LT NNC LInfo FactBox Card"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC LInfo FactBox Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenLIFD(var P: TestPage "LT NNC LInfo FactBox Document"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LInfo FactBox Document".
    local procedure ReadLIFD(var P: TestPage "LT NNC LInfo FactBox Document"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Info.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC LEmpty ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenLECL(var P: TestPage "LT NNC LEmpty ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LEmpty ListPlus".
    local procedure ReadLECL(var P: TestPage "LT NNC LEmpty ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC LEmpty Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenLECC(var P: TestPage "LT NNC LEmpty Card"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LEmpty Card".
    local procedure ReadLECC(var P: TestPage "LT NNC LEmpty Card"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC LEmpty Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenLECD(var P: TestPage "LT NNC LEmpty Document"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LEmpty Document".
    local procedure ReadLECD(var P: TestPage "LT NNC LEmpty Document"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC LEmpty FactBox ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenLEFL(var P: TestPage "LT NNC LEmpty FactBox ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LEmpty FactBox ListPlus".
    local procedure ReadLEFL(var P: TestPage "LT NNC LEmpty FactBox ListPlus"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC LEmpty FactBox Card" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenLEFC(var P: TestPage "LT NNC LEmpty FactBox Card"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LEmpty FactBox Card".
    local procedure ReadLEFC(var P: TestPage "LT NNC LEmpty FactBox Card"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC LEmpty FactBox Document" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenLEFD(var P: TestPage "LT NNC LEmpty FactBox Document"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LEmpty FactBox Document".
    local procedure ReadLEFD(var P: TestPage "LT NNC LEmpty FactBox Document"; Call: Text): Text
    begin
        case Call of
            'PartVisible':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Info Empty ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenMInfoEmpty(var P: TestPage "LT NNC Info Empty ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Info Empty ListPlus".
    local procedure ReadMInfoEmpty(var P: TestPage "LT NNC Info Empty ListPlus"; Call: Text): Text
    begin
        case Call of
            'Info':
                exit(Answer(P.Info.Visible()));
            'Empty':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Three ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenMThree(var P: TestPage "LT NNC Three ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Three ListPlus".
    local procedure ReadMThree(var P: TestPage "LT NNC Three ListPlus"; Call: Text): Text
    begin
        case Call of
            'Info':
                exit(Answer(P.Info.Visible()));
            'Empty':
                exit(Answer(P.Empty.Visible()));
            'Two':
                exit(Answer(P.Two.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC LinesInfoEmpty ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenMLinesInfoEmpty(var P: TestPage "LT NNC LinesInfoEmpty ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC LinesInfoEmpty ListPlus".
    local procedure ReadMLinesInfoEmpty(var P: TestPage "LT NNC LinesInfoEmpty ListPlus"; Call: Text): Text
    begin
        case Call of
            'Lines':
                exit(Answer(P.Lines.Visible()));
            'Info':
                exit(Answer(P.Info.Visible()));
            'Empty':
                exit(Answer(P.Empty.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Lines Three ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenMLinesThree(var P: TestPage "LT NNC Lines Three ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Lines Three ListPlus".
    local procedure ReadMLinesThree(var P: TestPage "LT NNC Lines Three ListPlus"; Call: Text): Text
    begin
        case Call of
            'Lines':
                exit(Answer(P.Lines.Visible()));
            'Info':
                exit(Answer(P.Info.Visible()));
            'Empty':
                exit(Answer(P.Empty.Visible()));
            'Two':
                exit(Answer(P.Two.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Lines Two ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenMLinesTwo(var P: TestPage "LT NNC Lines Two ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Lines Two ListPlus".
    local procedure ReadMLinesTwo(var P: TestPage "LT NNC Lines Two ListPlus"; Call: Text): Text
    begin
        case Call of
            'Lines':
                exit(Answer(P.Lines.Visible()));
            'Two':
                exit(Answer(P.Two.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Lines Ten ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenMLinesTen(var P: TestPage "LT NNC Lines Ten ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Lines Ten ListPlus".
    local procedure ReadMLinesTen(var P: TestPage "LT NNC Lines Ten ListPlus"; Call: Text): Text
    begin
        case Call of
            'Lines':
                exit(Answer(P.Lines.Visible()));
            'Ten':
                exit(Answer(P.Ten.Visible()));
        end;
        Error('No call %1', Call);
    end;

    // Opens "LT NNC Lines Typed ListPlus" on the route: OpenNew, OpenEdit or OpenView, with a stored host (HostRow) or on an empty table
    // (Empty), then New() for a route that ends in _New.
    local procedure OpenMLinesTyped(var P: TestPage "LT NNC Lines Typed ListPlus"; Route: Text)
    begin
        if Route.Contains('HostRow') then
            AddHost();
        case true of
            Route.StartsWith('OpenNew'):
                P.OpenNew();
            Route.StartsWith('OpenEdit'):
                P.OpenEdit();
            Route.StartsWith('OpenView'):
                P.OpenView();
        end;
        Observer.Observe('open', '[' + Log.Take() + ']');
        if Route.EndsWith('_New') then begin
            P.New();
            Observer.Observe('new_log', '[' + Log.Take() + ']');
            Observer.Observe('new_rows', Rows());
        end;
    end;

    // The first call on a part of "LT NNC Lines Typed ListPlus".
    local procedure ReadMLinesTyped(var P: TestPage "LT NNC Lines Typed ListPlus"; Call: Text): Text
    begin
        case Call of
            'Lines':
                exit(Answer(P.Lines.Visible()));
            'Typed':
                exit(Answer(P.Typed.Visible()));
        end;
        Error('No call %1', Call);
    end;

    [Test]
    procedure LinesInfo_Content_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLICL(P, 'OpenNew_New');
        AfterRead('read', ReadLICL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLICL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadLICL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLICL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadLICL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLICL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadLICL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLICL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadLICL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_Card_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC LInfo Card";
    begin
        Log.Reset();
        Initialize();
        OpenLICC(P, 'OpenNew');
        AfterRead('read', ReadLICC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo Card";
    begin
        Log.Reset();
        Initialize();
        OpenLICC(P, 'OpenNew_New');
        AfterRead('read', ReadLICC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo Card";
    begin
        Log.Reset();
        Initialize();
        OpenLICC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadLICC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo Card";
    begin
        Log.Reset();
        Initialize();
        OpenLICC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadLICC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo Card";
    begin
        Log.Reset();
        Initialize();
        OpenLICC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadLICC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo Card";
    begin
        Log.Reset();
        Initialize();
        OpenLICC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadLICC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_Document_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC LInfo Document";
    begin
        Log.Reset();
        Initialize();
        OpenLICD(P, 'OpenNew');
        AfterRead('read', ReadLICD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo Document";
    begin
        Log.Reset();
        Initialize();
        OpenLICD(P, 'OpenNew_New');
        AfterRead('read', ReadLICD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo Document";
    begin
        Log.Reset();
        Initialize();
        OpenLICD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadLICD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo Document";
    begin
        Log.Reset();
        Initialize();
        OpenLICD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadLICD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo Document";
    begin
        Log.Reset();
        Initialize();
        OpenLICD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadLICD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_Content_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo Document";
    begin
        Log.Reset();
        Initialize();
        OpenLICD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadLICD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_ListPlus_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLIFL(P, 'OpenNew');
        AfterRead('read', ReadLIFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLIFL(P, 'OpenNew_New');
        AfterRead('read', ReadLIFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLIFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadLIFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLIFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadLIFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLIFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadLIFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLIFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadLIFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_Card_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenLIFC(P, 'OpenNew');
        AfterRead('read', ReadLIFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenLIFC(P, 'OpenNew_New');
        AfterRead('read', ReadLIFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenLIFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadLIFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenLIFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadLIFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenLIFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadLIFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenLIFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadLIFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_Document_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenLIFD(P, 'OpenNew');
        AfterRead('read', ReadLIFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenLIFD(P, 'OpenNew_New');
        AfterRead('read', ReadLIFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenLIFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadLIFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenLIFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadLIFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenLIFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadLIFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesInfo_FactBox_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LInfo FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenLIFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadLIFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLECL(P, 'OpenNew_New');
        AfterRead('read', ReadLECL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLECL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadLECL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLECL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadLECL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLECL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadLECL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLECL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadLECL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_Card_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC LEmpty Card";
    begin
        Log.Reset();
        Initialize();
        OpenLECC(P, 'OpenNew');
        AfterRead('read', ReadLECC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty Card";
    begin
        Log.Reset();
        Initialize();
        OpenLECC(P, 'OpenNew_New');
        AfterRead('read', ReadLECC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty Card";
    begin
        Log.Reset();
        Initialize();
        OpenLECC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadLECC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty Card";
    begin
        Log.Reset();
        Initialize();
        OpenLECC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadLECC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty Card";
    begin
        Log.Reset();
        Initialize();
        OpenLECC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadLECC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty Card";
    begin
        Log.Reset();
        Initialize();
        OpenLECC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadLECC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_Document_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC LEmpty Document";
    begin
        Log.Reset();
        Initialize();
        OpenLECD(P, 'OpenNew');
        AfterRead('read', ReadLECD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty Document";
    begin
        Log.Reset();
        Initialize();
        OpenLECD(P, 'OpenNew_New');
        AfterRead('read', ReadLECD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty Document";
    begin
        Log.Reset();
        Initialize();
        OpenLECD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadLECD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty Document";
    begin
        Log.Reset();
        Initialize();
        OpenLECD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadLECD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty Document";
    begin
        Log.Reset();
        Initialize();
        OpenLECD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadLECD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_Content_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty Document";
    begin
        Log.Reset();
        Initialize();
        OpenLECD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadLECD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_ListPlus_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLEFL(P, 'OpenNew');
        AfterRead('read', ReadLEFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_ListPlus_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLEFL(P, 'OpenNew_New');
        AfterRead('read', ReadLEFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_ListPlus_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLEFL(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadLEFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_ListPlus_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLEFL(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadLEFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_ListPlus_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLEFL(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadLEFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_ListPlus_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenLEFL(P, 'OpenView_Empty_New');
        AfterRead('read', ReadLEFL(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_Card_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenLEFC(P, 'OpenNew');
        AfterRead('read', ReadLEFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_Card_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenLEFC(P, 'OpenNew_New');
        AfterRead('read', ReadLEFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_Card_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenLEFC(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadLEFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_Card_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenLEFC(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadLEFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_Card_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenLEFC(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadLEFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_Card_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox Card";
    begin
        Log.Reset();
        Initialize();
        OpenLEFC(P, 'OpenView_Empty_New');
        AfterRead('read', ReadLEFC(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_Document_OpenNew_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenLEFD(P, 'OpenNew');
        AfterRead('read', ReadLEFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_Document_OpenNew_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenLEFD(P, 'OpenNew_New');
        AfterRead('read', ReadLEFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_Document_OpenEdit_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenLEFD(P, 'OpenEdit_HostRow_New');
        AfterRead('read', ReadLEFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_Document_OpenEdit_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenLEFD(P, 'OpenEdit_Empty_New');
        AfterRead('read', ReadLEFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_Document_OpenView_HostRow_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenLEFD(P, 'OpenView_HostRow_New');
        AfterRead('read', ReadLEFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '1|H1/Stored');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '1|H1/Stored');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|H1/Stored');
        Observer.Verify();
    end;

    [Test]
    procedure LinesEmpty_FactBox_Document_OpenView_Empty_New_PartVisible()
    var
        P: TestPage "LT NNC LEmpty FactBox Document";
    begin
        Log.Reset();
        Initialize();
        OpenLEFD(P, 'OpenView_Empty_New');
        AfterRead('read', ReadLEFD(P, 'PartVisible'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('new_log', '[]');
        Observer.Expect('new_rows', '0');
        Observer.Expect('read', 'true');
        Observer.Expect('read_log', '[]');
        Observer.Expect('read_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_InfoEmpty_Info_Empty()
    var
        P: TestPage "LT NNC Info Empty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenMInfoEmpty(P, 'OpenNew');
        AfterRead('read1_Info', ReadMInfoEmpty(P, 'Info'));
        AfterRead('read2_Empty', ReadMInfoEmpty(P, 'Empty'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Info', 'true');
        Observer.Expect('read1_Info_log', '[]');
        Observer.Expect('read1_Info_rows', '0');
        Observer.Expect('read2_Empty', 'true');
        Observer.Expect('read2_Empty_log', '[]');
        Observer.Expect('read2_Empty_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_InfoEmpty_Empty_Info()
    var
        P: TestPage "LT NNC Info Empty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenMInfoEmpty(P, 'OpenNew');
        AfterRead('read1_Empty', ReadMInfoEmpty(P, 'Empty'));
        AfterRead('read2_Info', ReadMInfoEmpty(P, 'Info'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Empty', 'true');
        Observer.Expect('read1_Empty_log', '[]');
        Observer.Expect('read1_Empty_rows', '0');
        Observer.Expect('read2_Info', 'true');
        Observer.Expect('read2_Info_log', '[]');
        Observer.Expect('read2_Info_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_Three_Info_Empty_Two()
    var
        P: TestPage "LT NNC Three ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenMThree(P, 'OpenNew');
        AfterRead('read1_Info', ReadMThree(P, 'Info'));
        AfterRead('read2_Empty', ReadMThree(P, 'Empty'));
        AfterRead('read3_Two', ReadMThree(P, 'Two'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Info', 'true');
        Observer.Expect('read1_Info_log', '[]');
        Observer.Expect('read1_Info_rows', '0');
        Observer.Expect('read2_Empty', 'true');
        Observer.Expect('read2_Empty_log', '[]');
        Observer.Expect('read2_Empty_rows', '0');
        Observer.Expect('read3_Two', 'true');
        Observer.Expect('read3_Two_log', '[]');
        Observer.Expect('read3_Two_rows', '0');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesInfoEmpty_Lines_Info_Empty()
    var
        P: TestPage "LT NNC LinesInfoEmpty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenMLinesInfoEmpty(P, 'OpenNew');
        AfterRead('read1_Lines', ReadMLinesInfoEmpty(P, 'Lines'));
        AfterRead('read2_Info', ReadMLinesInfoEmpty(P, 'Info'));
        AfterRead('read3_Empty', ReadMLinesInfoEmpty(P, 'Empty'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_Info', 'true');
        Observer.Expect('read2_Info_log', '[]');
        Observer.Expect('read2_Info_rows', '1|/');
        Observer.Expect('read3_Empty', 'true');
        Observer.Expect('read3_Empty_log', '[]');
        Observer.Expect('read3_Empty_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesInfoEmpty_Info_Empty_Lines()
    var
        P: TestPage "LT NNC LinesInfoEmpty ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenMLinesInfoEmpty(P, 'OpenNew');
        AfterRead('read1_Info', ReadMLinesInfoEmpty(P, 'Info'));
        AfterRead('read2_Empty', ReadMLinesInfoEmpty(P, 'Empty'));
        AfterRead('read3_Lines', ReadMLinesInfoEmpty(P, 'Lines'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Info', 'true');
        Observer.Expect('read1_Info_log', '[]');
        Observer.Expect('read1_Info_rows', '0');
        Observer.Expect('read2_Empty', 'true');
        Observer.Expect('read2_Empty_log', '[]');
        Observer.Expect('read2_Empty_rows', '0');
        Observer.Expect('read3_Lines', 'true');
        Observer.Expect('read3_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read3_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesThree_Lines_Info_Empty_Two()
    var
        P: TestPage "LT NNC Lines Three ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenMLinesThree(P, 'OpenNew');
        AfterRead('read1_Lines', ReadMLinesThree(P, 'Lines'));
        AfterRead('read2_Info', ReadMLinesThree(P, 'Info'));
        AfterRead('read3_Empty', ReadMLinesThree(P, 'Empty'));
        AfterRead('read4_Two', ReadMLinesThree(P, 'Two'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_Info', 'true');
        Observer.Expect('read2_Info_log', '[]');
        Observer.Expect('read2_Info_rows', '1|/');
        Observer.Expect('read3_Empty', 'true');
        Observer.Expect('read3_Empty_log', '[]');
        Observer.Expect('read3_Empty_rows', '1|/');
        Observer.Expect('read4_Two', 'true');
        Observer.Expect('read4_Two_log', '[]');
        Observer.Expect('read4_Two_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesThree_Two_Lines()
    var
        P: TestPage "LT NNC Lines Three ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenMLinesThree(P, 'OpenNew');
        AfterRead('read1_Two', ReadMLinesThree(P, 'Two'));
        AfterRead('read2_Lines', ReadMLinesThree(P, 'Lines'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Two', 'true');
        Observer.Expect('read1_Two_log', '[]');
        Observer.Expect('read1_Two_rows', '0');
        Observer.Expect('read2_Lines', 'true');
        Observer.Expect('read2_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read2_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesTwo_Lines_Two()
    var
        P: TestPage "LT NNC Lines Two ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenMLinesTwo(P, 'OpenNew');
        AfterRead('read1_Lines', ReadMLinesTwo(P, 'Lines'));
        AfterRead('read2_Two', ReadMLinesTwo(P, 'Two'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_Two', 'true');
        Observer.Expect('read2_Two_log', '[]');
        Observer.Expect('read2_Two_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesTen_Lines_Ten()
    var
        P: TestPage "LT NNC Lines Ten ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenMLinesTen(P, 'OpenNew');
        AfterRead('read1_Lines', ReadMLinesTen(P, 'Lines'));
        AfterRead('read2_Ten', ReadMLinesTen(P, 'Ten'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_Ten', 'true');
        Observer.Expect('read2_Ten_log', '[]');
        Observer.Expect('read2_Ten_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesTyped_Lines_Typed()
    var
        P: TestPage "LT NNC Lines Typed ListPlus";
    begin
        Log.Reset();
        Initialize();
        OpenMLinesTyped(P, 'OpenNew');
        AfterRead('read1_Lines', ReadMLinesTyped(P, 'Lines'));
        AfterRead('read2_Typed', ReadMLinesTyped(P, 'Typed'));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_Typed', 'true');
        Observer.Expect('read2_Typed_log', '[]');
        Observer.Expect('read2_Typed_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesThreeTen_Lines_Tens()
    var
        P: TestPage "LT NNC Lines ThreeTen ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_TenA', Answer(P.TenA.Visible()));
        AfterRead('read3_TenB', Answer(P.TenB.Visible()));
        AfterRead('read4_TenC', Answer(P.TenC.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_TenA', 'true');
        Observer.Expect('read2_TenA_log', '[]');
        Observer.Expect('read2_TenA_rows', '1|/');
        Observer.Expect('read3_TenB', 'true');
        Observer.Expect('read3_TenB_log', '[]');
        Observer.Expect('read3_TenB_rows', '1|/');
        Observer.Expect('read4_TenC', 'true');
        Observer.Expect('read4_TenC_log', '[]');
        Observer.Expect('read4_TenC_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesThreeTen_Tens_Lines()
    var
        P: TestPage "LT NNC Lines ThreeTen ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_TenA', Answer(P.TenA.Visible()));
        AfterRead('read2_TenB', Answer(P.TenB.Visible()));
        AfterRead('read3_TenC', Answer(P.TenC.Visible()));
        AfterRead('read4_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_TenA', 'true');
        Observer.Expect('read1_TenA_log', '[]');
        Observer.Expect('read1_TenA_rows', '0');
        Observer.Expect('read2_TenB', 'true');
        Observer.Expect('read2_TenB_log', '[]');
        Observer.Expect('read2_TenB_rows', '0');
        Observer.Expect('read3_TenC', 'true');
        Observer.Expect('read3_TenC_log', '[]');
        Observer.Expect('read3_TenC_rows', '0');
        Observer.Expect('read4_Lines', 'true');
        Observer.Expect('read4_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read4_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_ThreeTenLines_Lines_Tens()
    var
        P: TestPage "LT NNC ThreeTen Lines ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_TenA', Answer(P.TenA.Visible()));
        AfterRead('read3_TenB', Answer(P.TenB.Visible()));
        AfterRead('read4_TenC', Answer(P.TenC.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_TenA', 'true');
        Observer.Expect('read2_TenA_log', '[]');
        Observer.Expect('read2_TenA_rows', '1|/');
        Observer.Expect('read3_TenB', 'true');
        Observer.Expect('read3_TenB_log', '[]');
        Observer.Expect('read3_TenB_rows', '1|/');
        Observer.Expect('read4_TenC', 'true');
        Observer.Expect('read4_TenC_log', '[]');
        Observer.Expect('read4_TenC_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_ThreeTenLines_Tens_Lines()
    var
        P: TestPage "LT NNC ThreeTen Lines ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_TenA', Answer(P.TenA.Visible()));
        AfterRead('read2_TenB', Answer(P.TenB.Visible()));
        AfterRead('read3_TenC', Answer(P.TenC.Visible()));
        AfterRead('read4_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_TenA', 'true');
        Observer.Expect('read1_TenA_log', '[]');
        Observer.Expect('read1_TenA_rows', '0');
        Observer.Expect('read2_TenB', 'true');
        Observer.Expect('read2_TenB_log', '[]');
        Observer.Expect('read2_TenB_rows', '0');
        Observer.Expect('read3_TenC', 'true');
        Observer.Expect('read3_TenC_log', '[]');
        Observer.Expect('read3_TenC_rows', '0');
        Observer.Expect('read4_Lines', 'true');
        Observer.Expect('read4_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read4_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_TypedMix_Lines_Rest()
    var
        P: TestPage "LT NNC Typed Mix ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_Typed', Answer(P.Typed.Visible()));
        AfterRead('read3_Ten', Answer(P.Ten.Visible()));
        AfterRead('read4_Two', Answer(P.Two.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_Typed', 'true');
        Observer.Expect('read2_Typed_log', '[]');
        Observer.Expect('read2_Typed_rows', '1|/');
        Observer.Expect('read3_Ten', 'true');
        Observer.Expect('read3_Ten_log', '[]');
        Observer.Expect('read3_Ten_rows', '1|/');
        Observer.Expect('read4_Two', 'true');
        Observer.Expect('read4_Two_log', '[]');
        Observer.Expect('read4_Two_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_TypedMix_Rest_Lines()
    var
        P: TestPage "LT NNC Typed Mix ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Typed', Answer(P.Typed.Visible()));
        AfterRead('read2_Ten', Answer(P.Ten.Visible()));
        AfterRead('read3_Two', Answer(P.Two.Visible()));
        AfterRead('read4_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Typed', 'true');
        Observer.Expect('read1_Typed_log', '[]');
        Observer.Expect('read1_Typed_rows', '0');
        Observer.Expect('read2_Ten', 'true');
        Observer.Expect('read2_Ten_log', '[]');
        Observer.Expect('read2_Ten_rows', '0');
        Observer.Expect('read3_Two', 'true');
        Observer.Expect('read3_Two_log', '[]');
        Observer.Expect('read3_Two_rows', '0');
        Observer.Expect('read4_Lines', 'true');
        Observer.Expect('read4_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read4_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_Typed3Lines_Lines_Typed()
    var
        P: TestPage "LT NNC Typed3 Lines ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_TypedA', Answer(P.TypedA.Visible()));
        AfterRead('read3_TypedB', Answer(P.TypedB.Visible()));
        AfterRead('read4_TypedC', Answer(P.TypedC.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_TypedA', 'true');
        Observer.Expect('read2_TypedA_log', '[]');
        Observer.Expect('read2_TypedA_rows', '1|/');
        Observer.Expect('read3_TypedB', 'true');
        Observer.Expect('read3_TypedB_log', '[]');
        Observer.Expect('read3_TypedB_rows', '1|/');
        Observer.Expect('read4_TypedC', 'true');
        Observer.Expect('read4_TypedC_log', '[]');
        Observer.Expect('read4_TypedC_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_Typed3Lines_Typed_Lines()
    var
        P: TestPage "LT NNC Typed3 Lines ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_TypedA', Answer(P.TypedA.Visible()));
        AfterRead('read2_TypedB', Answer(P.TypedB.Visible()));
        AfterRead('read3_TypedC', Answer(P.TypedC.Visible()));
        AfterRead('read4_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_TypedA', 'true');
        Observer.Expect('read1_TypedA_log', '[]');
        Observer.Expect('read1_TypedA_rows', '0');
        Observer.Expect('read2_TypedB', 'true');
        Observer.Expect('read2_TypedB_log', '[]');
        Observer.Expect('read2_TypedB_rows', '0');
        Observer.Expect('read3_TypedC', 'true');
        Observer.Expect('read3_TypedC_log', '[]');
        Observer.Expect('read3_TypedC_rows', '0');
        Observer.Expect('read4_Lines', 'true');
        Observer.Expect('read4_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read4_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesMixTen_Lines_Mixes()
    var
        P: TestPage "LT NNC Lines MixTen ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_MixA', Answer(P.MixA.Visible()));
        AfterRead('read3_MixB', Answer(P.MixB.Visible()));
        AfterRead('read4_MixC', Answer(P.MixC.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_MixA', 'true');
        Observer.Expect('read2_MixA_log', '[]');
        Observer.Expect('read2_MixA_rows', '1|/');
        Observer.Expect('read3_MixB', 'true');
        Observer.Expect('read3_MixB_log', '[]');
        Observer.Expect('read3_MixB_rows', '1|/');
        Observer.Expect('read4_MixC', 'true');
        Observer.Expect('read4_MixC_log', '[]');
        Observer.Expect('read4_MixC_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesMixTen_Mixes_Lines()
    var
        P: TestPage "LT NNC Lines MixTen ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_MixA', Answer(P.MixA.Visible()));
        AfterRead('read2_MixB', Answer(P.MixB.Visible()));
        AfterRead('read3_MixC', Answer(P.MixC.Visible()));
        AfterRead('read4_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_MixA', 'true');
        Observer.Expect('read1_MixA_log', '[]');
        Observer.Expect('read1_MixA_rows', '0');
        Observer.Expect('read2_MixB', 'true');
        Observer.Expect('read2_MixB_log', '[]');
        Observer.Expect('read2_MixB_rows', '0');
        Observer.Expect('read3_MixC', 'true');
        Observer.Expect('read3_MixC_log', '[]');
        Observer.Expect('read3_MixC_rows', '0');
        Observer.Expect('read4_Lines', 'true');
        Observer.Expect('read4_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read4_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_MixTenLines_Lines_Mixes()
    var
        P: TestPage "LT NNC MixTen Lines ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_MixA', Answer(P.MixA.Visible()));
        AfterRead('read3_MixB', Answer(P.MixB.Visible()));
        AfterRead('read4_MixC', Answer(P.MixC.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_MixA', 'true');
        Observer.Expect('read2_MixA_log', '[]');
        Observer.Expect('read2_MixA_rows', '1|/');
        Observer.Expect('read3_MixB', 'true');
        Observer.Expect('read3_MixB_log', '[]');
        Observer.Expect('read3_MixB_rows', '1|/');
        Observer.Expect('read4_MixC', 'true');
        Observer.Expect('read4_MixC_log', '[]');
        Observer.Expect('read4_MixC_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_MixTenLines_Mixes_Lines()
    var
        P: TestPage "LT NNC MixTen Lines ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_MixA', Answer(P.MixA.Visible()));
        AfterRead('read2_MixB', Answer(P.MixB.Visible()));
        AfterRead('read3_MixC', Answer(P.MixC.Visible()));
        AfterRead('read4_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_MixA', 'true');
        Observer.Expect('read1_MixA_log', '[]');
        Observer.Expect('read1_MixA_rows', '0');
        Observer.Expect('read2_MixB', 'true');
        Observer.Expect('read2_MixB_log', '[]');
        Observer.Expect('read2_MixB_rows', '0');
        Observer.Expect('read3_MixC', 'true');
        Observer.Expect('read3_MixC_log', '[]');
        Observer.Expect('read3_MixC_rows', '0');
        Observer.Expect('read4_Lines', 'true');
        Observer.Expect('read4_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read4_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesFour_Lines_Rest()
    var
        P: TestPage "LT NNC Lines Four ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_InfoA', Answer(P.InfoA.Visible()));
        AfterRead('read3_InfoB', Answer(P.InfoB.Visible()));
        AfterRead('read4_InfoC', Answer(P.InfoC.Visible()));
        AfterRead('read5_InfoD', Answer(P.InfoD.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_InfoA', 'true');
        Observer.Expect('read2_InfoA_log', '[]');
        Observer.Expect('read2_InfoA_rows', '1|/');
        Observer.Expect('read3_InfoB', 'true');
        Observer.Expect('read3_InfoB_log', '[]');
        Observer.Expect('read3_InfoB_rows', '1|/');
        Observer.Expect('read4_InfoC', 'true');
        Observer.Expect('read4_InfoC_log', '[]');
        Observer.Expect('read4_InfoC_rows', '1|/');
        Observer.Expect('read5_InfoD', 'true');
        Observer.Expect('read5_InfoD_log', '[]');
        Observer.Expect('read5_InfoD_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesFour_Rest_Lines()
    var
        P: TestPage "LT NNC Lines Four ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_InfoA', Answer(P.InfoA.Visible()));
        AfterRead('read2_InfoB', Answer(P.InfoB.Visible()));
        AfterRead('read3_InfoC', Answer(P.InfoC.Visible()));
        AfterRead('read4_InfoD', Answer(P.InfoD.Visible()));
        AfterRead('read5_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_InfoA', 'true');
        Observer.Expect('read1_InfoA_log', '[]');
        Observer.Expect('read1_InfoA_rows', '0');
        Observer.Expect('read2_InfoB', 'true');
        Observer.Expect('read2_InfoB_log', '[]');
        Observer.Expect('read2_InfoB_rows', '0');
        Observer.Expect('read3_InfoC', 'true');
        Observer.Expect('read3_InfoC_log', '[]');
        Observer.Expect('read3_InfoC_rows', '0');
        Observer.Expect('read4_InfoD', 'true');
        Observer.Expect('read4_InfoD_log', '[]');
        Observer.Expect('read4_InfoD_rows', '0');
        Observer.Expect('read5_Lines', 'true');
        Observer.Expect('read5_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read5_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesFive_Lines_Rest()
    var
        P: TestPage "LT NNC Lines Five ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_InfoA', Answer(P.InfoA.Visible()));
        AfterRead('read3_InfoB', Answer(P.InfoB.Visible()));
        AfterRead('read4_InfoC', Answer(P.InfoC.Visible()));
        AfterRead('read5_InfoD', Answer(P.InfoD.Visible()));
        AfterRead('read6_InfoE', Answer(P.InfoE.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_InfoA', 'true');
        Observer.Expect('read2_InfoA_log', '[]');
        Observer.Expect('read2_InfoA_rows', '1|/');
        Observer.Expect('read3_InfoB', 'true');
        Observer.Expect('read3_InfoB_log', '[]');
        Observer.Expect('read3_InfoB_rows', '1|/');
        Observer.Expect('read4_InfoC', 'true');
        Observer.Expect('read4_InfoC_log', '[]');
        Observer.Expect('read4_InfoC_rows', '1|/');
        Observer.Expect('read5_InfoD', 'true');
        Observer.Expect('read5_InfoD_log', '[]');
        Observer.Expect('read5_InfoD_rows', '1|/');
        Observer.Expect('read6_InfoE', 'true');
        Observer.Expect('read6_InfoE_log', '[]');
        Observer.Expect('read6_InfoE_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesFive_Rest_Lines()
    var
        P: TestPage "LT NNC Lines Five ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_InfoA', Answer(P.InfoA.Visible()));
        AfterRead('read2_InfoB', Answer(P.InfoB.Visible()));
        AfterRead('read3_InfoC', Answer(P.InfoC.Visible()));
        AfterRead('read4_InfoD', Answer(P.InfoD.Visible()));
        AfterRead('read5_InfoE', Answer(P.InfoE.Visible()));
        AfterRead('read6_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_InfoA', 'true');
        Observer.Expect('read1_InfoA_log', '[]');
        Observer.Expect('read1_InfoA_rows', '0');
        Observer.Expect('read2_InfoB', 'true');
        Observer.Expect('read2_InfoB_log', '[]');
        Observer.Expect('read2_InfoB_rows', '0');
        Observer.Expect('read3_InfoC', 'true');
        Observer.Expect('read3_InfoC_log', '[]');
        Observer.Expect('read3_InfoC_rows', '0');
        Observer.Expect('read4_InfoD', 'true');
        Observer.Expect('read4_InfoD_log', '[]');
        Observer.Expect('read4_InfoD_rows', '0');
        Observer.Expect('read5_InfoE', 'true');
        Observer.Expect('read5_InfoE_log', '[]');
        Observer.Expect('read5_InfoE_rows', '0');
        Observer.Expect('read6_Lines', 'true');
        Observer.Expect('read6_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read6_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesTwelve_Lines_Rest()
    var
        P: TestPage "LT NNC Lines Twelve ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_InfoA', Answer(P.InfoA.Visible()));
        AfterRead('read3_InfoB', Answer(P.InfoB.Visible()));
        AfterRead('read4_InfoC', Answer(P.InfoC.Visible()));
        AfterRead('read5_InfoD', Answer(P.InfoD.Visible()));
        AfterRead('read6_InfoE', Answer(P.InfoE.Visible()));
        AfterRead('read7_InfoF', Answer(P.InfoF.Visible()));
        AfterRead('read8_InfoG', Answer(P.InfoG.Visible()));
        AfterRead('read9_InfoH', Answer(P.InfoH.Visible()));
        AfterRead('read10_InfoI', Answer(P.InfoI.Visible()));
        AfterRead('read11_InfoJ', Answer(P.InfoJ.Visible()));
        AfterRead('read12_InfoK', Answer(P.InfoK.Visible()));
        AfterRead('read13_InfoL', Answer(P.InfoL.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_InfoA', 'true');
        Observer.Expect('read2_InfoA_log', '[]');
        Observer.Expect('read2_InfoA_rows', '1|/');
        Observer.Expect('read3_InfoB', 'true');
        Observer.Expect('read3_InfoB_log', '[]');
        Observer.Expect('read3_InfoB_rows', '1|/');
        Observer.Expect('read4_InfoC', 'true');
        Observer.Expect('read4_InfoC_log', '[]');
        Observer.Expect('read4_InfoC_rows', '1|/');
        Observer.Expect('read5_InfoD', 'true');
        Observer.Expect('read5_InfoD_log', '[]');
        Observer.Expect('read5_InfoD_rows', '1|/');
        Observer.Expect('read6_InfoE', 'true');
        Observer.Expect('read6_InfoE_log', '[]');
        Observer.Expect('read6_InfoE_rows', '1|/');
        Observer.Expect('read7_InfoF', 'true');
        Observer.Expect('read7_InfoF_log', '[]');
        Observer.Expect('read7_InfoF_rows', '1|/');
        Observer.Expect('read8_InfoG', 'true');
        Observer.Expect('read8_InfoG_log', '[]');
        Observer.Expect('read8_InfoG_rows', '1|/');
        Observer.Expect('read9_InfoH', 'true');
        Observer.Expect('read9_InfoH_log', '[]');
        Observer.Expect('read9_InfoH_rows', '1|/');
        Observer.Expect('read10_InfoI', 'true');
        Observer.Expect('read10_InfoI_log', '[]');
        Observer.Expect('read10_InfoI_rows', '1|/');
        Observer.Expect('read11_InfoJ', 'true');
        Observer.Expect('read11_InfoJ_log', '[]');
        Observer.Expect('read11_InfoJ_rows', '1|/');
        Observer.Expect('read12_InfoK', 'true');
        Observer.Expect('read12_InfoK_log', '[]');
        Observer.Expect('read12_InfoK_rows', '1|/');
        Observer.Expect('read13_InfoL', 'true');
        Observer.Expect('read13_InfoL_log', '[]');
        Observer.Expect('read13_InfoL_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesTwelve_Rest_Lines()
    var
        P: TestPage "LT NNC Lines Twelve ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_InfoA', Answer(P.InfoA.Visible()));
        AfterRead('read2_InfoB', Answer(P.InfoB.Visible()));
        AfterRead('read3_InfoC', Answer(P.InfoC.Visible()));
        AfterRead('read4_InfoD', Answer(P.InfoD.Visible()));
        AfterRead('read5_InfoE', Answer(P.InfoE.Visible()));
        AfterRead('read6_InfoF', Answer(P.InfoF.Visible()));
        AfterRead('read7_InfoG', Answer(P.InfoG.Visible()));
        AfterRead('read8_InfoH', Answer(P.InfoH.Visible()));
        AfterRead('read9_InfoI', Answer(P.InfoI.Visible()));
        AfterRead('read10_InfoJ', Answer(P.InfoJ.Visible()));
        AfterRead('read11_InfoK', Answer(P.InfoK.Visible()));
        AfterRead('read12_InfoL', Answer(P.InfoL.Visible()));
        AfterRead('read13_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_InfoA', 'true');
        Observer.Expect('read1_InfoA_log', '[]');
        Observer.Expect('read1_InfoA_rows', '0');
        Observer.Expect('read2_InfoB', 'true');
        Observer.Expect('read2_InfoB_log', '[]');
        Observer.Expect('read2_InfoB_rows', '0');
        Observer.Expect('read3_InfoC', 'true');
        Observer.Expect('read3_InfoC_log', '[]');
        Observer.Expect('read3_InfoC_rows', '0');
        Observer.Expect('read4_InfoD', 'true');
        Observer.Expect('read4_InfoD_log', '[]');
        Observer.Expect('read4_InfoD_rows', '0');
        Observer.Expect('read5_InfoE', 'true');
        Observer.Expect('read5_InfoE_log', '[]');
        Observer.Expect('read5_InfoE_rows', '0');
        Observer.Expect('read6_InfoF', 'true');
        Observer.Expect('read6_InfoF_log', '[]');
        Observer.Expect('read6_InfoF_rows', '0');
        Observer.Expect('read7_InfoG', 'true');
        Observer.Expect('read7_InfoG_log', '[]');
        Observer.Expect('read7_InfoG_rows', '0');
        Observer.Expect('read8_InfoH', 'true');
        Observer.Expect('read8_InfoH_log', '[]');
        Observer.Expect('read8_InfoH_rows', '0');
        Observer.Expect('read9_InfoI', 'true');
        Observer.Expect('read9_InfoI_log', '[]');
        Observer.Expect('read9_InfoI_rows', '0');
        Observer.Expect('read10_InfoJ', 'true');
        Observer.Expect('read10_InfoJ_log', '[]');
        Observer.Expect('read10_InfoJ_rows', '0');
        Observer.Expect('read11_InfoK', 'true');
        Observer.Expect('read11_InfoK_log', '[]');
        Observer.Expect('read11_InfoK_rows', '0');
        Observer.Expect('read12_InfoL', 'true');
        Observer.Expect('read12_InfoL_log', '[]');
        Observer.Expect('read12_InfoL_rows', '0');
        Observer.Expect('read13_Lines', 'true');
        Observer.Expect('read13_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read13_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesEleven_Lines_Rest()
    var
        P: TestPage "LT NNC Lines Eleven ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_Eleven', Answer(P.Eleven.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_Eleven', 'true');
        Observer.Expect('read2_Eleven_log', '[]');
        Observer.Expect('read2_Eleven_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesEleven_Rest_Lines()
    var
        P: TestPage "LT NNC Lines Eleven ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Eleven', Answer(P.Eleven.Visible()));
        AfterRead('read2_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Eleven', 'true');
        Observer.Expect('read1_Eleven_log', '[]');
        Observer.Expect('read1_Eleven_rows', '0');
        Observer.Expect('read2_Lines', 'true');
        Observer.Expect('read2_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read2_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesF25_Lines_Rest()
    var
        P: TestPage "LT NNC Lines F25 ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_TwentyFive', Answer(P.TwentyFive.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_TwentyFive', 'true');
        Observer.Expect('read2_TwentyFive_log', '[]');
        Observer.Expect('read2_TwentyFive_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesF25_Rest_Lines()
    var
        P: TestPage "LT NNC Lines F25 ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_TwentyFive', Answer(P.TwentyFive.Visible()));
        AfterRead('read2_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_TwentyFive', 'true');
        Observer.Expect('read1_TwentyFive_log', '[]');
        Observer.Expect('read1_TwentyFive_rows', '0');
        Observer.Expect('read2_Lines', 'true');
        Observer.Expect('read2_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read2_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesMix_Lines_Rest()
    var
        P: TestPage "LT NNC Lines Mix ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_Info', Answer(P.Info.Visible()));
        AfterRead('read3_Lines2', Answer(P.Lines2.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_Info', 'true');
        Observer.Expect('read2_Info_log', '[]');
        Observer.Expect('read2_Info_rows', '1|/');
        Observer.Expect('read3_Lines2', 'true');
        Observer.Expect('read3_Lines2_log', '[]');
        Observer.Expect('read3_Lines2_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesMix_Rest_Lines()
    var
        P: TestPage "LT NNC Lines Mix ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Info', Answer(P.Info.Visible()));
        AfterRead('read2_Lines2', Answer(P.Lines2.Visible()));
        AfterRead('read3_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Info', 'true');
        Observer.Expect('read1_Info_log', '[]');
        Observer.Expect('read1_Info_rows', '0');
        Observer.Expect('read2_Lines2', 'true');
        Observer.Expect('read2_Lines2_log', '[H.OnInsert:/;]');
        Observer.Expect('read2_Lines2_rows', '1|/');
        Observer.Expect('read3_Lines', 'true');
        Observer.Expect('read3_Lines_log', '[]');
        Observer.Expect('read3_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesDecimal_Lines_Rest()
    var
        P: TestPage "LT NNC Lines Decimal ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_Amount', Answer(P.Amount.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_Amount', 'true');
        Observer.Expect('read2_Amount_log', '[]');
        Observer.Expect('read2_Amount_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesDecimal_Rest_Lines()
    var
        P: TestPage "LT NNC Lines Decimal ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Amount', Answer(P.Amount.Visible()));
        AfterRead('read2_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Amount', 'true');
        Observer.Expect('read1_Amount_log', '[]');
        Observer.Expect('read1_Amount_rows', '0');
        Observer.Expect('read2_Lines', 'true');
        Observer.Expect('read2_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read2_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesFB_Lines_Rest()
    var
        P: TestPage "LT NNC Lines FB ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Lines', Answer(P.Lines.Visible()));
        AfterRead('read2_Info', Answer(P.Info.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Lines', 'true');
        Observer.Expect('read1_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read1_Lines_rows', '1|/');
        Observer.Expect('read2_Info', 'true');
        Observer.Expect('read2_Info_log', '[]');
        Observer.Expect('read2_Info_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;

    [Test]
    procedure Multi_LinesFB_Rest_Lines()
    var
        P: TestPage "LT NNC Lines FB ListPlus";
    begin
        Log.Reset();
        Initialize();
        P.OpenNew();
        Observer.Observe('open', '[' + Log.Take() + ']');
        AfterRead('read1_Info', Answer(P.Info.Visible()));
        AfterRead('read2_Lines', Answer(P.Lines.Visible()));
        P.Close();
        AfterClose();
        Observer.Expect('open', '[]');
        Observer.Expect('read1_Info', 'true');
        Observer.Expect('read1_Info_log', '[]');
        Observer.Expect('read1_Info_rows', '0');
        Observer.Expect('read2_Lines', 'true');
        Observer.Expect('read2_Lines_log', '[H.OnInsert:/;]');
        Observer.Expect('read2_Lines_rows', '1|/');
        Observer.Expect('close_log', '[]');
        Observer.Expect('close_rows', '1|/');
        Observer.Verify();
    end;
}
