namespace ALLanguage.IsolationProbe;

using System.Utilities;

// Request pages with SaveValues = true by what their controls are bound to (AL Runner issue 12637):
// record fields, an array element, a Text variable beside an Integer field, the reverse, one Text
// variable, one Integer variable. 57922..57927 run by Report.Run, 57860..57865 through a report
// variable, 57866 by the static Report.RunModal. Cells of SdSaveValuesShapes.Codeunit.al.

report 57922 "LT SD SVS Fields"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(TxC; Setup.Tx) { ApplicationArea = All; }
                field(NuC; Setup.Nu) { ApplicationArea = All; }
            }
        }
    }

    var
        Setup: Record "LT SD SVR Setup";
}

report 57923 "LT SD SVS Array"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(TxC; Texts[2]) { ApplicationArea = All; }
                field(NuC; Numbers[2]) { ApplicationArea = All; }
            }
        }
    }

    var
        Texts: array[2] of Text[50];
        Numbers: array[2] of Integer;
}

report 57924 "LT SD SVS Text Var Field"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(TxC; Tx) { ApplicationArea = All; }
                field(NuC; Setup.Nu) { ApplicationArea = All; }
            }
        }
    }

    var
        Setup: Record "LT SD SVR Setup";
        Tx: Text[50];
}

report 57925 "LT SD SVS Int Var Field"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(NuC; Nu) { ApplicationArea = All; }
                field(TxC; Setup.Tx) { ApplicationArea = All; }
            }
        }
    }

    var
        Setup: Record "LT SD SVR Setup";
        Nu: Integer;
}

report 57926 "LT SD SVS Text Var"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(TxC; Tx) { ApplicationArea = All; }
            }
        }
    }

    var
        Tx: Text[50];
}

report 57927 "LT SD SVS Int Var"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(NuC; Nu) { ApplicationArea = All; }
            }
        }
    }

    var
        Nu: Integer;
}

report 57860 "LT SD SVV Fields"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(TxC; Setup.Tx) { ApplicationArea = All; }
                field(NuC; Setup.Nu) { ApplicationArea = All; }
            }
        }
    }

    var
        Setup: Record "LT SD SVR Setup";
}

report 57861 "LT SD SVV Array"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(TxC; Texts[2]) { ApplicationArea = All; }
                field(NuC; Numbers[2]) { ApplicationArea = All; }
            }
        }
    }

    var
        Texts: array[2] of Text[50];
        Numbers: array[2] of Integer;
}

report 57862 "LT SD SVV Text Var Field"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(TxC; Tx) { ApplicationArea = All; }
                field(NuC; Setup.Nu) { ApplicationArea = All; }
            }
        }
    }

    var
        Setup: Record "LT SD SVR Setup";
        Tx: Text[50];
}

report 57863 "LT SD SVV Int Var Field"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(NuC; Nu) { ApplicationArea = All; }
                field(TxC; Setup.Tx) { ApplicationArea = All; }
            }
        }
    }

    var
        Setup: Record "LT SD SVR Setup";
        Nu: Integer;
}

report 57864 "LT SD SVV Text Var"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(TxC; Tx) { ApplicationArea = All; }
            }
        }
    }

    var
        Tx: Text[50];
}

report 57865 "LT SD SVV Int Var"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(NuC; Nu) { ApplicationArea = All; }
            }
        }
    }

    var
        Nu: Integer;
}

report 57866 "LT SD SVM Text Var"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer) { DataItemTableView = where(Number = const(1)); }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(TxC; Tx) { ApplicationArea = All; }
            }
        }
    }

    var
        Tx: Text[50];
}
