namespace ALLanguage.IsolationProbe;

using System.Utilities;

// Reports of "LT SD SVR Ext Tests". E1 to E3: the report extension adds a child data item. E4: it adds a
// trigger on the data item. Each logs the extension's own variables. Ext Array binds an array element.
report 57896 "LT SD SVR Ext E1"
{
    ProcessingOnly = true;
    dataset { dataitem(Item; "Integer") { DataItemTableView = where(Number = const(1)); } }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(BC; BaseText) { ApplicationArea = All; } } }
    }
    var
        BaseText: Text;
}

reportextension 57888 "LT SD SVR Ext E1 Ext" extends "LT SD SVR Ext E1"
{
    dataset
    {
        addlast(Item)
        {
            dataitem(Extra; "LT SD SVR Row")
            {
                trigger OnPreDataItem()
                begin
                    Log.Add('<' + XText + '|' + Format(XBool) + '|' + Format(XInt) + '>');
                    CurrReport.Break();
                end;
            }
        }
    }
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(XTC; XText) { ApplicationArea = All; }
                field(XBC; XBool) { ApplicationArea = All; }
                field(XIC; XInt) { ApplicationArea = All; }
            }
        }
    }
    var
        Log: Codeunit "LT SD SVR Ext Log";
        XText: Text;
        XBool: Boolean;
        XInt: Integer;
}

report 57897 "LT SD SVR Ext E2"
{
    ProcessingOnly = true;
    dataset { dataitem(Item; "Integer") { DataItemTableView = where(Number = const(1)); } }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(BC; BaseText) { ApplicationArea = All; } } }
    }
    var
        BaseText: Text;
}

reportextension 57889 "LT SD SVR Ext E2 Ext" extends "LT SD SVR Ext E2"
{
    dataset
    {
        addlast(Item)
        {
            dataitem(Extra; "LT SD SVR Row")
            {
                trigger OnPreDataItem()
                begin
                    Log.Add('<' + XText + '|' + Format(XBool) + '|' + Format(XInt) + '>');
                    CurrReport.Break();
                end;
            }
        }
    }
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(XTC; XText) { ApplicationArea = All; }
                field(XBC; XBool) { ApplicationArea = All; }
                field(XIC; XInt) { ApplicationArea = All; }
            }
        }
    }
    var
        Log: Codeunit "LT SD SVR Ext Log";
        XText: Text;
        XBool: Boolean;
        XInt: Integer;
}

report 57898 "LT SD SVR Ext E3"
{
    ProcessingOnly = true;
    dataset { dataitem(Item; "Integer") { DataItemTableView = where(Number = const(1)); } }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(BC; BaseText) { ApplicationArea = All; } } }
    }
    var
        BaseText: Text;
}

reportextension 57890 "LT SD SVR Ext E3 Ext" extends "LT SD SVR Ext E3"
{
    dataset
    {
        addlast(Item)
        {
            dataitem(Extra; "LT SD SVR Row")
            {
                trigger OnPreDataItem()
                begin
                    Log.Add('<' + XText + '|' + Format(XBool) + '|' + Format(XInt) + '>');
                    CurrReport.Break();
                end;
            }
        }
    }
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(XTC; XText) { ApplicationArea = All; }
                field(XBC; XBool) { ApplicationArea = All; }
                field(XIC; XInt) { ApplicationArea = All; }
            }
        }
    }
    var
        Log: Codeunit "LT SD SVR Ext Log";
        XText: Text;
        XBool: Boolean;
        XInt: Integer;
}

report 57899 "LT SD SVR Ext E4"
{
    ProcessingOnly = true;
    dataset { dataitem(Item; "Integer") { DataItemTableView = where(Number = const(1)); } }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(BC; BaseText) { ApplicationArea = All; } } }
    }
    var
        BaseText: Text;
}

reportextension 57892 "LT SD SVR Ext E4 Ext" extends "LT SD SVR Ext E4"
{
    dataset
    {
        modify(Item)
        {
            trigger OnAfterPreDataItem()
            begin
                Log.Add('<' + XText + '|' + Format(XBool) + '|' + Format(XInt) + '>');
                CurrReport.Break();
            end;
        }
    }
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(XTC; XText) { ApplicationArea = All; }
                field(XBC; XBool) { ApplicationArea = All; }
                field(XIC; XInt) { ApplicationArea = All; }
            }
        }
    }
    var
        Log: Codeunit "LT SD SVR Ext Log";
        XText: Text;
        XBool: Boolean;
        XInt: Integer;
}

report 57900 "LT SD SVR Ext Array"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Item; "LT SD SVR Row")
        {
            trigger OnPreDataItem()
            begin
                Log.Add('<' + Arr[2] + '>');
                CurrReport.Break();
            end;
        }
    }
    requestpage
    {
        SaveValues = true;
        layout { area(Content) { field(AC; Arr[2]) { ApplicationArea = All; } } }
    }
    var
        Log: Codeunit "LT SD SVR Ext Log";
        Arr: array[3] of Text;
}
