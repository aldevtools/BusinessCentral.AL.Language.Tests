// More fixtures of ModalCloseHostMatrix.al: a part in the FactBoxes area of a List, Document, ListPlus and Worksheet host
// (F3..F10; the Card ones are H11 and H12), four List hosts that are the lookup page of a table (K1/K2 content parts,
// K3/K4 FactBoxes; odd ListPart, even CardPart), a page whose fields look these tables up, and the holder of the TestPages.

table 95469 "LT MXS L1"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT MXS K1";

    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 95470 "LT MXS L2"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT MXS K2";

    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 95471 "LT MXS L3"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT MXS K3";

    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 95472 "LT MXS L4"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT MXS K4";

    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 95473 "LT MXS Ask"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; R1; Integer) { TableRelation = "LT MXS L1".Id; }
        field(3; R2; Integer) { TableRelation = "LT MXS L2".Id; }
        field(4; R3; Integer) { TableRelation = "LT MXS L3".Id; }
        field(5; R4; Integer) { TableRelation = "LT MXS L4".Id; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 95469 "LT MXS Ask"
{
    PageType = Card;
    SourceTable = "LT MXS Ask";
    layout
    {
        area(Content)
        {
            field(R1; Rec.R1) { ApplicationArea = All; }
            field(R2; Rec.R2) { ApplicationArea = All; }
            field(R3; Rec.R3) { ApplicationArea = All; }
            field(R4; Rec.R4) { ApplicationArea = All; }
        }
    }
}

page 95470 "LT MXS F3"
{
    PageType = List;
    SourceTable = "LT MXS Row";
    layout
    {
        area(Content) { repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } } part(O; "LT MXS Other") { ApplicationArea = All; } }
        area(FactBoxes) { part(R; "LT MXS LP") { ApplicationArea = All; } }
    }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95471 "LT MXS F4"
{
    PageType = List;
    SourceTable = "LT MXS Row";
    layout
    {
        area(Content) { repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } } part(O; "LT MXS Other") { ApplicationArea = All; } }
        area(FactBoxes) { part(R; "LT MXS CP") { ApplicationArea = All; } }
    }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95472 "LT MXS F5"
{
    PageType = Document;
    SourceTable = "LT MXS Row";
    layout
    {
        area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } part(O; "LT MXS Other") { ApplicationArea = All; } }
        area(FactBoxes) { part(R; "LT MXS LP") { ApplicationArea = All; } }
    }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95473 "LT MXS F6"
{
    PageType = Document;
    SourceTable = "LT MXS Row";
    layout
    {
        area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } part(O; "LT MXS Other") { ApplicationArea = All; } }
        area(FactBoxes) { part(R; "LT MXS CP") { ApplicationArea = All; } }
    }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95474 "LT MXS F7"
{
    PageType = ListPlus;
    SourceTable = "LT MXS Row";
    layout
    {
        area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } part(O; "LT MXS Other") { ApplicationArea = All; } }
        area(FactBoxes) { part(R; "LT MXS LP") { ApplicationArea = All; } }
    }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95475 "LT MXS F8"
{
    PageType = ListPlus;
    SourceTable = "LT MXS Row";
    layout
    {
        area(Content) { field(Id; Rec.Id) { ApplicationArea = All; } part(O; "LT MXS Other") { ApplicationArea = All; } }
        area(FactBoxes) { part(R; "LT MXS CP") { ApplicationArea = All; } }
    }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95476 "LT MXS F9"
{
    PageType = Worksheet;
    SourceTable = "LT MXS Row";
    layout
    {
        area(Content) { repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } } part(O; "LT MXS Other") { ApplicationArea = All; } }
        area(FactBoxes) { part(R; "LT MXS LP") { ApplicationArea = All; } }
    }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95477 "LT MXS F10"
{
    PageType = Worksheet;
    SourceTable = "LT MXS Row";
    layout
    {
        area(Content) { repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } } part(O; "LT MXS Other") { ApplicationArea = All; } }
        area(FactBoxes) { part(R; "LT MXS CP") { ApplicationArea = All; } }
    }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95478 "LT MXS K1"
{
    PageType = List;
    SourceTable = "LT MXS L1";
    layout { area(Content) { repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } } part(O; "LT MXS Other") { ApplicationArea = All; } part(R; "LT MXS LP") { ApplicationArea = All; } } }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95479 "LT MXS K2"
{
    PageType = List;
    SourceTable = "LT MXS L2";
    layout { area(Content) { repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } } part(O; "LT MXS Other") { ApplicationArea = All; } part(R; "LT MXS CP") { ApplicationArea = All; } } }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95480 "LT MXS K3"
{
    PageType = List;
    SourceTable = "LT MXS L3";
    layout
    {
        area(Content) { repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } } part(O; "LT MXS Other") { ApplicationArea = All; } }
        area(FactBoxes) { part(R; "LT MXS LP") { ApplicationArea = All; } }
    }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

page 95481 "LT MXS K4"
{
    PageType = List;
    SourceTable = "LT MXS L4";
    layout
    {
        area(Content) { repeater(G) { field(Id; Rec.Id) { ApplicationArea = All; } } part(O; "LT MXS Other") { ApplicationArea = All; } }
        area(FactBoxes) { part(R; "LT MXS CP") { ApplicationArea = All; } }
    }
    trigger OnQueryClosePage(A: Action): Boolean var T: Codeunit "LT MXS Log"; begin T.Mark('H.t'); exit(true); end;
    trigger OnClosePage() var T: Codeunit "LT MXS Log"; begin T.Mark('H.c'); end;
}

// The TestPages of the hosts. A test declares a local variable of this codeunit, so each cell starts with its own TestPages.
// N: per page type (Card, List, Document, ListPlus, Worksheet) the hosts with a ListPart and a CardPart content part, then
// with a ListPart and a CardPart in FactBoxes. Op: E, V, N open the page, K invokes OK(), C closes it.
codeunit 95469 "LT MXS Driver"
{
    var
        P1: TestPage "LT MXS H1";
        P2: TestPage "LT MXS H2";
        P3: TestPage "LT MXS H11";
        P4: TestPage "LT MXS H12";
        P5: TestPage "LT MXS H3";
        P6: TestPage "LT MXS H4";
        P7: TestPage "LT MXS F3";
        P8: TestPage "LT MXS F4";
        P9: TestPage "LT MXS H5";
        P10: TestPage "LT MXS H6";
        P11: TestPage "LT MXS F5";
        P12: TestPage "LT MXS F6";
        P13: TestPage "LT MXS H7";
        P14: TestPage "LT MXS H8";
        P15: TestPage "LT MXS F7";
        P16: TestPage "LT MXS F8";
        P17: TestPage "LT MXS H9";
        P18: TestPage "LT MXS H10";
        P19: TestPage "LT MXS F9";
        P20: TestPage "LT MXS F10";

    procedure Step(N: Integer; Op: Text)
    begin
        case N of
            1:
                case Op of
                    'E': P1.OpenEdit();
                    'V': P1.OpenView();
                    'N': P1.OpenNew();
                    'K': P1.OK().Invoke();
                    'C': P1.Close();
                end;
            2:
                case Op of
                    'E': P2.OpenEdit();
                    'V': P2.OpenView();
                    'N': P2.OpenNew();
                    'K': P2.OK().Invoke();
                    'C': P2.Close();
                end;
            3:
                case Op of
                    'E': P3.OpenEdit();
                    'V': P3.OpenView();
                    'N': P3.OpenNew();
                    'K': P3.OK().Invoke();
                    'C': P3.Close();
                end;
            4:
                case Op of
                    'E': P4.OpenEdit();
                    'V': P4.OpenView();
                    'N': P4.OpenNew();
                    'K': P4.OK().Invoke();
                    'C': P4.Close();
                end;
            5:
                case Op of
                    'E': P5.OpenEdit();
                    'V': P5.OpenView();
                    'N': P5.OpenNew();
                    'K': P5.OK().Invoke();
                    'C': P5.Close();
                end;
            6:
                case Op of
                    'E': P6.OpenEdit();
                    'V': P6.OpenView();
                    'N': P6.OpenNew();
                    'K': P6.OK().Invoke();
                    'C': P6.Close();
                end;
            7:
                case Op of
                    'E': P7.OpenEdit();
                    'V': P7.OpenView();
                    'N': P7.OpenNew();
                    'K': P7.OK().Invoke();
                    'C': P7.Close();
                end;
            8:
                case Op of
                    'E': P8.OpenEdit();
                    'V': P8.OpenView();
                    'N': P8.OpenNew();
                    'K': P8.OK().Invoke();
                    'C': P8.Close();
                end;
            9:
                case Op of
                    'E': P9.OpenEdit();
                    'V': P9.OpenView();
                    'N': P9.OpenNew();
                    'K': P9.OK().Invoke();
                    'C': P9.Close();
                end;
            10:
                case Op of
                    'E': P10.OpenEdit();
                    'V': P10.OpenView();
                    'N': P10.OpenNew();
                    'K': P10.OK().Invoke();
                    'C': P10.Close();
                end;
            11:
                case Op of
                    'E': P11.OpenEdit();
                    'V': P11.OpenView();
                    'N': P11.OpenNew();
                    'K': P11.OK().Invoke();
                    'C': P11.Close();
                end;
            12:
                case Op of
                    'E': P12.OpenEdit();
                    'V': P12.OpenView();
                    'N': P12.OpenNew();
                    'K': P12.OK().Invoke();
                    'C': P12.Close();
                end;
            13:
                case Op of
                    'E': P13.OpenEdit();
                    'V': P13.OpenView();
                    'N': P13.OpenNew();
                    'K': P13.OK().Invoke();
                    'C': P13.Close();
                end;
            14:
                case Op of
                    'E': P14.OpenEdit();
                    'V': P14.OpenView();
                    'N': P14.OpenNew();
                    'K': P14.OK().Invoke();
                    'C': P14.Close();
                end;
            15:
                case Op of
                    'E': P15.OpenEdit();
                    'V': P15.OpenView();
                    'N': P15.OpenNew();
                    'K': P15.OK().Invoke();
                    'C': P15.Close();
                end;
            16:
                case Op of
                    'E': P16.OpenEdit();
                    'V': P16.OpenView();
                    'N': P16.OpenNew();
                    'K': P16.OK().Invoke();
                    'C': P16.Close();
                end;
            17:
                case Op of
                    'E': P17.OpenEdit();
                    'V': P17.OpenView();
                    'N': P17.OpenNew();
                    'K': P17.OK().Invoke();
                    'C': P17.Close();
                end;
            18:
                case Op of
                    'E': P18.OpenEdit();
                    'V': P18.OpenView();
                    'N': P18.OpenNew();
                    'K': P18.OK().Invoke();
                    'C': P18.Close();
                end;
            19:
                case Op of
                    'E': P19.OpenEdit();
                    'V': P19.OpenView();
                    'N': P19.OpenNew();
                    'K': P19.OK().Invoke();
                    'C': P19.Close();
                end;
            20:
                case Op of
                    'E': P20.OpenEdit();
                    'V': P20.OpenView();
                    'N': P20.OpenNew();
                    'K': P20.OK().Invoke();
                    'C': P20.Close();
                end;
        end;
    end;
}
