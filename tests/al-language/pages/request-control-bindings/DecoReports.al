// the reports of "LT PQ Deco Tests": three Code controls (report variable, record field, array element),
// one report per property that decorates them

// the log of "LT PQ Deco Tests" only
codeunit 65341 "LT PQ Deco Log"
{
    SingleInstance = true;

    var
        T: Text;

    procedure Reset()
    begin
        T := '';
    end;

    procedure Add(S: Text)
    begin
        T += S + '|';
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;
}

report 65320 "LT PQ Deco Plain"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(cG; gCd) { ApplicationArea = All; }
                    field(cR; R."Cd") { ApplicationArea = All; }
                    field(cA; aCd[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

report 65321 "LT PQ Deco CtlEditable"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(cG; gCd) { ApplicationArea = All; Editable = false; }
                    field(cR; R."Cd") { ApplicationArea = All; Editable = false; }
                    field(cA; aCd[2]) { ApplicationArea = All; Editable = false; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

report 65322 "LT PQ Deco CtlEnabled"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(cG; gCd) { ApplicationArea = All; Enabled = false; }
                    field(cR; R."Cd") { ApplicationArea = All; Enabled = false; }
                    field(cA; aCd[2]) { ApplicationArea = All; Enabled = false; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

report 65323 "LT PQ Deco CtlVisible"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(cG; gCd) { ApplicationArea = All; Visible = false; }
                    field(cR; R."Cd") { ApplicationArea = All; Visible = false; }
                    field(cA; aCd[2]) { ApplicationArea = All; Visible = false; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

report 65324 "LT PQ Deco GrpEditable"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    Editable = false;

                    field(cG; gCd) { ApplicationArea = All; }
                    field(cR; R."Cd") { ApplicationArea = All; }
                    field(cA; aCd[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

report 65325 "LT PQ Deco GrpEnabled"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    Enabled = false;

                    field(cG; gCd) { ApplicationArea = All; }
                    field(cR; R."Cd") { ApplicationArea = All; }
                    field(cA; aCd[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

report 65326 "LT PQ Deco GrpVisible"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    Visible = false;

                    field(cG; gCd) { ApplicationArea = All; }
                    field(cR; R."Cd") { ApplicationArea = All; }
                    field(cA; aCd[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

report 65327 "LT PQ Deco PageEditable"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        Editable = false;

        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(cG; gCd) { ApplicationArea = All; }
                    field(cR; R."Cd") { ApplicationArea = All; }
                    field(cA; aCd[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

report 65328 "LT PQ Deco ModCaption"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(cG; gCd) { ApplicationArea = All; }
                    field(cR; R."Cd") { ApplicationArea = All; }
                    field(cA; aCd[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

reportextension 65328 "LT PQ Deco ModCaption X" extends "LT PQ Deco ModCaption"
{
    requestpage
    {
        layout
        {
            modify(cG) { Caption = 'Modded'; }
            modify(cR) { Caption = 'Modded'; }
            modify(cA) { Caption = 'Modded'; }
        }
    }
}

report 65329 "LT PQ Deco ModEditable"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(cG; gCd) { ApplicationArea = All; }
                    field(cR; R."Cd") { ApplicationArea = All; }
                    field(cA; aCd[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

reportextension 65329 "LT PQ Deco ModEditable X" extends "LT PQ Deco ModEditable"
{
    requestpage
    {
        layout
        {
            modify(cG) { Editable = false; }
            modify(cR) { Editable = false; }
            modify(cA) { Editable = false; }
        }
    }
}

report 65330 "LT PQ Deco ModVisible"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(cG; gCd) { ApplicationArea = All; }
                    field(cR; R."Cd") { ApplicationArea = All; }
                    field(cA; aCd[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

reportextension 65330 "LT PQ Deco ModVisible X" extends "LT PQ Deco ModVisible"
{
    requestpage
    {
        layout
        {
            modify(cG) { Visible = false; }
            modify(cR) { Visible = false; }
            modify(cA) { Visible = false; }
        }
    }
}

report 65331 "LT PQ Deco ExtBefore"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(cG; gCd) { ApplicationArea = All; }
                    field(cR; R."Cd") { ApplicationArea = All; }
                    field(cA; aCd[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

reportextension 65331 "LT PQ Deco ExtBefore X" extends "LT PQ Deco ExtBefore"
{
    requestpage
    {
        layout
        {
            modify(cG)
            {
                trigger OnBeforeValidate()
                begin
                    XL.Add('before');
                end;
            }
            modify(cR)
            {
                trigger OnBeforeValidate()
                begin
                    XL.Add('before');
                end;
            }
            modify(cA)
            {
                trigger OnBeforeValidate()
                begin
                    XL.Add('before');
                end;
            }
        }
    }

    var
        XL: Codeunit "LT PQ Deco Log";
}

report 65332 "LT PQ Deco ExtAfter"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(I; Integer) { DataItemTableView = where(Number = const(1)); }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(cG; gCd) { ApplicationArea = All; }
                    field(cR; R."Cd") { ApplicationArea = All; }
                    field(cA; aCd[2]) { ApplicationArea = All; }
                }
            }
        }
    }

    var
        R: Record "LT PQ Rec";
        gCd: Code[10];
        aCd: array[2] of Code[10];

    trigger OnInitReport()
    begin
        gCd := 'ABC';
        R."Cd" := 'ABC';
        aCd[2] := 'ABC';
    end;
}

reportextension 65332 "LT PQ Deco ExtAfter X" extends "LT PQ Deco ExtAfter"
{
    requestpage
    {
        layout
        {
            modify(cG)
            {
                trigger OnAfterValidate()
                begin
                    XL.Add('after');
                end;
            }
            modify(cR)
            {
                trigger OnAfterValidate()
                begin
                    XL.Add('after');
                end;
            }
            modify(cA)
            {
                trigger OnAfterValidate()
                begin
                    XL.Add('after');
                end;
            }
        }
    }

    var
        XL: Codeunit "LT PQ Deco Log";
}
