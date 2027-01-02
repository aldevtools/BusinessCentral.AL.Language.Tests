// Fixtures of codeunits 87778 and 87779: reports with SaveValues = true on the request page, and report extensions that add request page fields bound to
// extension globals.
// local object: the reports and their extensions are under test, and the stored values are kept per report.
enum 87771 "RPT SVX Color"
{
    Extensible = true;

    value(0; Red) { Caption = 'Red'; }
    value(1; Green) { Caption = 'Green'; }
    value(2; Blue) { Caption = 'Blue'; }
}

report 87772 "RPT SVX Types"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(BaseInt; BaseIntVal) { ApplicationArea = All; Caption = 'Base int'; }
                }
            }
        }
    }

    var
        BaseIntVal: Integer;
}

reportextension 87773 "RPT SVX Types Ext" extends "RPT SVX Types"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtInt; ExtIntVal) { ApplicationArea = All; Caption = 'Ext int'; }
                field(ExtDec; ExtDecVal) { ApplicationArea = All; Caption = 'Ext dec'; }
                field(ExtDate; ExtDateVal) { ApplicationArea = All; Caption = 'Ext date'; }
                field(ExtOpt; ExtOptVal) { ApplicationArea = All; Caption = 'Ext opt'; }
                field(ExtEnum; ExtEnumVal) { ApplicationArea = All; Caption = 'Ext enum'; }
                field(ExtCode; ExtCodeVal) { ApplicationArea = All; Caption = 'Ext code'; }
                field(ExtGuid; ExtGuidVal) { ApplicationArea = All; Caption = 'Ext guid'; }
                field(ExtDateTime; ExtDateTimeVal) { ApplicationArea = All; Caption = 'Ext datetime'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext OnPreReport int=' + Format(ExtIntVal, 0, 9) + ' dec=' + Format(ExtDecVal, 0, 9) + ' date=' + Format(ExtDateVal, 0, 9) +
          ' opt=' + Format(ExtOptVal, 0, 9) + ' enum=' + Format(ExtEnumVal, 0, 9) + ' code=' + ExtCodeVal + ' guid=' + Format(ExtGuidVal, 0, 9) +
          ' datetime=' + Format(ExtDateTimeVal, 0, 9));
    end;

    procedure SetTypes(NewInt: Integer; NewDec: Decimal; NewDate: Date; NewOpt: Option First,Second,Third; NewEnum: Enum "RPT SVX Color"; NewCode: Code[20]; NewGuid: Guid; NewDateTime: DateTime)
    begin
        ExtIntVal := NewInt;
        ExtDecVal := NewDec;
        ExtDateVal := NewDate;
        ExtOptVal := NewOpt;
        ExtEnumVal := NewEnum;
        ExtCodeVal := NewCode;
        ExtGuidVal := NewGuid;
        ExtDateTimeVal := NewDateTime;
    end;

    procedure SetOnlyInt(NewInt: Integer)
    begin
        ExtIntVal := NewInt;
    end;

    var
        Log: Codeunit "RPT SVX Types Log";
        ExtIntVal: Integer;
        ExtDecVal: Decimal;
        ExtDateVal: Date;
        ExtOptVal: Option First,Second,Third;
        ExtEnumVal: Enum "RPT SVX Color";
        ExtCodeVal: Code[20];
        ExtGuidVal: Guid;
        ExtDateTimeVal: DateTime;
}

report 87774 "RPT SVX Close"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(BaseText; BaseTextVal) { ApplicationArea = All; Caption = 'Base text'; }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('base OnPreReport text=' + BaseTextVal);
    end;

    var
        Log: Codeunit "RPT SVX Log";
        BaseTextVal: Text[30];
}

reportextension 87775 "RPT SVX Close Ext" extends "RPT SVX Close"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtText; ExtTextVal) { ApplicationArea = All; Caption = 'Ext text'; }
                field(ExtInt; ExtIntVal) { ApplicationArea = All; Caption = 'Ext int'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext OnPreReport text=' + ExtTextVal + ' int=' + Format(ExtIntVal, 0, 9));
    end;

    var
        Log: Codeunit "RPT SVX Log";
        ExtTextVal: Text[30];
        ExtIntVal: Integer;
}

report 87776 "RPT SVX Data"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(BaseTextCol; BaseTextVal) { }
            column(BaseFlagCol; BaseFlagVal) { }
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(BaseText; BaseTextVal) { ApplicationArea = All; Caption = 'Base text'; }
                    field(BaseFlag; BaseFlagVal) { ApplicationArea = All; Caption = 'Base flag'; }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('base OnPreReport text=' + BaseTextVal + ' flag=' + Format(BaseFlagVal, 0, 9));
    end;

    procedure SetBase(NewText: Text[30]; NewFlag: Boolean)
    begin
        BaseTextVal := NewText;
        BaseFlagVal := NewFlag;
    end;

    // Asks a builtin about the text and writes nothing.
    procedure BaseHas(Part: Text): Boolean
    begin
        exit(BaseTextVal.Contains(Part));
    end;

    // Hands both variables to a procedure with var parameters that writes nothing.
    procedure BaseByVarRead(): Boolean
    begin
        exit(BaseReadOnly(BaseTextVal, BaseFlagVal));
    end;

    // Hands both variables to a procedure that writes the values they hold.
    procedure BaseByVarSame()
    begin
        BaseWrite(BaseTextVal, BaseFlagVal, BaseTextVal, BaseFlagVal);
    end;

    // Hands both variables to a procedure that writes other values.
    procedure BaseByVarWrite(NewText: Text[30]; NewFlag: Boolean)
    begin
        BaseWrite(BaseTextVal, BaseFlagVal, NewText, NewFlag);
    end;

    procedure BaseEvaluate(FlagAsText: Text): Boolean
    begin
        exit(Evaluate(BaseFlagVal, FlagAsText));
    end;

    local procedure BaseReadOnly(var TextValue: Text[30]; var FlagValue: Boolean): Boolean
    begin
        exit(FlagValue and (TextValue <> ''));
    end;

    local procedure BaseWrite(var TextValue: Text[30]; var FlagValue: Boolean; NewText: Text[30]; NewFlag: Boolean)
    begin
        TextValue := NewText;
        FlagValue := NewFlag;
    end;

    var
        Log: Codeunit "RPT SVX Log";
        BaseTextVal: Text[30];
        BaseFlagVal: Boolean;
}

reportextension 87777 "RPT SVX Data Ext" extends "RPT SVX Data"
{
    dataset
    {
        add(Row)
        {
            column(ExtTextCol; ExtTextVal) { }
            column(ExtFlagCol; ExtFlagVal) { }
        }
    }

    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtText; ExtTextVal) { ApplicationArea = All; Caption = 'Ext text'; }
                field(ExtFlag; ExtFlagVal) { ApplicationArea = All; Caption = 'Ext flag'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext OnPreReport text=' + ExtTextVal + ' flag=' + Format(ExtFlagVal, 0, 9));
    end;

    procedure SetExt(NewText: Text[30]; NewFlag: Boolean)
    begin
        ExtTextVal := NewText;
        ExtFlagVal := NewFlag;
    end;

    procedure SetExtWhen(NewText: Text[30]; NewFlag: Boolean)
    begin
        if NewText <> '' then
            ExtTextVal := NewText;
        if NewFlag then
            ExtFlagVal := true;
    end;

    // Asks a builtin about the text and writes nothing.
    procedure ExtHas(Part: Text): Boolean
    begin
        exit(ExtTextVal.Contains(Part));
    end;

    // Hands both variables to a procedure with var parameters that writes nothing.
    procedure ExtByVarRead(): Boolean
    begin
        exit(ExtReadOnly(ExtTextVal, ExtFlagVal));
    end;

    // Hands both variables to a procedure that writes the values they hold.
    procedure ExtByVarSame()
    begin
        ExtWrite(ExtTextVal, ExtFlagVal, ExtTextVal, ExtFlagVal);
    end;

    // Hands both variables to a procedure that writes other values.
    procedure ExtByVarWrite(NewText: Text[30]; NewFlag: Boolean)
    begin
        ExtWrite(ExtTextVal, ExtFlagVal, NewText, NewFlag);
    end;

    procedure ExtEvaluate(FlagAsText: Text): Boolean
    begin
        exit(Evaluate(ExtFlagVal, FlagAsText));
    end;

    local procedure ExtReadOnly(var TextValue: Text[30]; var FlagValue: Boolean): Boolean
    begin
        exit(FlagValue and (TextValue <> ''));
    end;

    local procedure ExtWrite(var TextValue: Text[30]; var FlagValue: Boolean; NewText: Text[30]; NewFlag: Boolean)
    begin
        TextValue := NewText;
        FlagValue := NewFlag;
    end;

    var
        Log: Codeunit "RPT SVX Log";
        ExtTextVal: Text[30];
        ExtFlagVal: Boolean;
}

// The same report as 87776, but ProcessingOnly: only such a request page has the OK action.
report 87780 "RPT SVX Caller"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(BaseTextCol; BaseTextVal) { }
            column(BaseFlagCol; BaseFlagVal) { }
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(BaseText; BaseTextVal) { ApplicationArea = All; Caption = 'Base text'; }
                    field(BaseFlag; BaseFlagVal) { ApplicationArea = All; Caption = 'Base flag'; }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('base OnPreReport text=' + BaseTextVal + ' flag=' + Format(BaseFlagVal, 0, 9));
    end;

    procedure SetBase(NewText: Text[30]; NewFlag: Boolean)
    begin
        BaseTextVal := NewText;
        BaseFlagVal := NewFlag;
    end;

    // Asks a builtin about the text and writes nothing.
    procedure BaseHas(Part: Text): Boolean
    begin
        exit(BaseTextVal.Contains(Part));
    end;

    // Hands both variables to a procedure with var parameters that writes nothing.
    procedure BaseByVarRead(): Boolean
    begin
        exit(BaseReadOnly(BaseTextVal, BaseFlagVal));
    end;

    // Hands both variables to a procedure that writes the values they hold.
    procedure BaseByVarSame()
    begin
        BaseWrite(BaseTextVal, BaseFlagVal, BaseTextVal, BaseFlagVal);
    end;

    // Hands both variables to a procedure that writes other values.
    procedure BaseByVarWrite(NewText: Text[30]; NewFlag: Boolean)
    begin
        BaseWrite(BaseTextVal, BaseFlagVal, NewText, NewFlag);
    end;

    procedure BaseEvaluate(FlagAsText: Text): Boolean
    begin
        exit(Evaluate(BaseFlagVal, FlagAsText));
    end;

    local procedure BaseReadOnly(var TextValue: Text[30]; var FlagValue: Boolean): Boolean
    begin
        exit(FlagValue and (TextValue <> ''));
    end;

    local procedure BaseWrite(var TextValue: Text[30]; var FlagValue: Boolean; NewText: Text[30]; NewFlag: Boolean)
    begin
        TextValue := NewText;
        FlagValue := NewFlag;
    end;

    var
        Log: Codeunit "RPT SVX Log";
        BaseTextVal: Text[30];
        BaseFlagVal: Boolean;
}

reportextension 87781 "RPT SVX Caller Ext" extends "RPT SVX Caller"
{
    dataset
    {
        add(Row)
        {
            column(ExtTextCol; ExtTextVal) { }
            column(ExtFlagCol; ExtFlagVal) { }
        }
    }

    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtText; ExtTextVal) { ApplicationArea = All; Caption = 'Ext text'; }
                field(ExtFlag; ExtFlagVal) { ApplicationArea = All; Caption = 'Ext flag'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext OnPreReport text=' + ExtTextVal + ' flag=' + Format(ExtFlagVal, 0, 9));
    end;

    procedure SetExt(NewText: Text[30]; NewFlag: Boolean)
    begin
        ExtTextVal := NewText;
        ExtFlagVal := NewFlag;
    end;

    procedure SetExtWhen(NewText: Text[30]; NewFlag: Boolean)
    begin
        if NewText <> '' then
            ExtTextVal := NewText;
        if NewFlag then
            ExtFlagVal := true;
    end;

    // Asks a builtin about the text and writes nothing.
    procedure ExtHas(Part: Text): Boolean
    begin
        exit(ExtTextVal.Contains(Part));
    end;

    // Hands both variables to a procedure with var parameters that writes nothing.
    procedure ExtByVarRead(): Boolean
    begin
        exit(ExtReadOnly(ExtTextVal, ExtFlagVal));
    end;

    // Hands both variables to a procedure that writes the values they hold.
    procedure ExtByVarSame()
    begin
        ExtWrite(ExtTextVal, ExtFlagVal, ExtTextVal, ExtFlagVal);
    end;

    // Hands both variables to a procedure that writes other values.
    procedure ExtByVarWrite(NewText: Text[30]; NewFlag: Boolean)
    begin
        ExtWrite(ExtTextVal, ExtFlagVal, NewText, NewFlag);
    end;

    procedure ExtEvaluate(FlagAsText: Text): Boolean
    begin
        exit(Evaluate(ExtFlagVal, FlagAsText));
    end;

    local procedure ExtReadOnly(var TextValue: Text[30]; var FlagValue: Boolean): Boolean
    begin
        exit(FlagValue and (TextValue <> ''));
    end;

    local procedure ExtWrite(var TextValue: Text[30]; var FlagValue: Boolean; NewText: Text[30]; NewFlag: Boolean)
    begin
        TextValue := NewText;
        FlagValue := NewFlag;
    end;

    var
        Log: Codeunit "RPT SVX Log";
        ExtTextVal: Text[30];
        ExtFlagVal: Boolean;
}

// The extension changes the run and adds one request page field without a variable.
report 87981 "RPT SVX Label"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(BaseText; BaseTextVal) { ApplicationArea = All; Caption = 'Base text'; }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('base OnPreReport text=' + BaseTextVal);
    end;

    var
        Log: Codeunit "RPT SVX Writer Log";
        BaseTextVal: Text[30];
}

reportextension 87982 "RPT SVX Label Ext" extends "RPT SVX Label"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(Info; Format(DMY2Date(1, 2, 2030), 0, 9)) { ApplicationArea = All; Caption = 'Info'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext OnPreReport');
    end;

    var
        Log: Codeunit "RPT SVX Writer Log";
}

// Reports without SaveValues and without an extension.
report 87983 "RPT SVX Plain"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(Marker; MarkerVal) { ApplicationArea = All; Caption = 'Marker'; }
                }
            }
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre marker=' + MarkerVal);
    end;

    procedure SetMarker(NewMarker: Text[30])
    begin
        MarkerVal := NewMarker;
    end;

    procedure GetMarker(): Text
    begin
        exit(MarkerVal);
    end;

    var
        Log: Codeunit "RPT SVX Writer Log";
        MarkerVal: Text[30];
}

report 87984 "RPT SVX Plain Data"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(MarkerCol; MarkerVal) { }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(Marker; MarkerVal) { ApplicationArea = All; Caption = 'Marker'; }
                }
            }
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre marker=' + MarkerVal);
    end;

    procedure SetMarker(NewMarker: Text[30])
    begin
        MarkerVal := NewMarker;
    end;

    procedure GetMarker(): Text
    begin
        exit(MarkerVal);
    end;

    var
        Log: Codeunit "RPT SVX Writer Log";
        MarkerVal: Text[30];
}

// A data item whose filter the user can set on the request page, next to an extension field.
report 87985 "RPT SVX Filter"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 5));
            RequestFilterFields = Number;

            trigger OnPreDataItem()
            begin
                Log.Add('row filter=' + Row.GetFilter(Number));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Number, 0, 9));
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(BaseInt; BaseIntVal) { ApplicationArea = All; Caption = 'Base int'; }
                }
            }
        }
    }

    var
        Log: Codeunit "RPT SVX Writer Log";
        BaseIntVal: Integer;
}

reportextension 87986 "RPT SVX Filter Ext" extends "RPT SVX Filter"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtFlag; ExtFlagVal) { ApplicationArea = All; Caption = 'Ext flag'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext flag=' + Format(ExtFlagVal, 0, 9));
    end;

    var
        Log: Codeunit "RPT SVX Writer Log";
        ExtFlagVal: Boolean;
}

// The writer tests (codeunit 87981) get reports of their own, copies of 87780/87781 and 87776/87777, and a log of their own: a SingleInstance log
// belongs to one test codeunit.
report 88004 "RPT SVX WCaller"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(BaseTextCol; BaseTextVal) { }
            column(BaseFlagCol; BaseFlagVal) { }
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(BaseText; BaseTextVal) { ApplicationArea = All; Caption = 'Base text'; }
                    field(BaseFlag; BaseFlagVal) { ApplicationArea = All; Caption = 'Base flag'; }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('base OnPreReport text=' + BaseTextVal + ' flag=' + Format(BaseFlagVal, 0, 9));
    end;

    procedure SetBase(NewText: Text[30]; NewFlag: Boolean)
    begin
        BaseTextVal := NewText;
        BaseFlagVal := NewFlag;
    end;

    // Asks a builtin about the text and writes nothing.
    procedure BaseHas(Part: Text): Boolean
    begin
        exit(BaseTextVal.Contains(Part));
    end;

    // Hands both variables to a procedure with var parameters that writes nothing.
    procedure BaseByVarRead(): Boolean
    begin
        exit(BaseReadOnly(BaseTextVal, BaseFlagVal));
    end;

    // Hands both variables to a procedure that writes the values they hold.
    procedure BaseByVarSame()
    begin
        BaseWrite(BaseTextVal, BaseFlagVal, BaseTextVal, BaseFlagVal);
    end;

    // Hands both variables to a procedure that writes other values.
    procedure BaseByVarWrite(NewText: Text[30]; NewFlag: Boolean)
    begin
        BaseWrite(BaseTextVal, BaseFlagVal, NewText, NewFlag);
    end;

    procedure BaseEvaluate(FlagAsText: Text): Boolean
    begin
        exit(Evaluate(BaseFlagVal, FlagAsText));
    end;

    local procedure BaseReadOnly(var TextValue: Text[30]; var FlagValue: Boolean): Boolean
    begin
        exit(FlagValue and (TextValue <> ''));
    end;

    local procedure BaseWrite(var TextValue: Text[30]; var FlagValue: Boolean; NewText: Text[30]; NewFlag: Boolean)
    begin
        TextValue := NewText;
        FlagValue := NewFlag;
    end;

    var
        Log: Codeunit "RPT SVX Writer Log";
        BaseTextVal: Text[30];
        BaseFlagVal: Boolean;
}

reportextension 88006 "RPT SVX WCaller Ext" extends "RPT SVX WCaller"
{
    dataset
    {
        add(Row)
        {
            column(ExtTextCol; ExtTextVal) { }
            column(ExtFlagCol; ExtFlagVal) { }
        }
    }

    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtText; ExtTextVal) { ApplicationArea = All; Caption = 'Ext text'; }
                field(ExtFlag; ExtFlagVal) { ApplicationArea = All; Caption = 'Ext flag'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext OnPreReport text=' + ExtTextVal + ' flag=' + Format(ExtFlagVal, 0, 9));
    end;

    procedure SetExt(NewText: Text[30]; NewFlag: Boolean)
    begin
        ExtTextVal := NewText;
        ExtFlagVal := NewFlag;
    end;

    procedure SetExtWhen(NewText: Text[30]; NewFlag: Boolean)
    begin
        if NewText <> '' then
            ExtTextVal := NewText;
        if NewFlag then
            ExtFlagVal := true;
    end;

    // Asks a builtin about the text and writes nothing.
    procedure ExtHas(Part: Text): Boolean
    begin
        exit(ExtTextVal.Contains(Part));
    end;

    // Hands both variables to a procedure with var parameters that writes nothing.
    procedure ExtByVarRead(): Boolean
    begin
        exit(ExtReadOnly(ExtTextVal, ExtFlagVal));
    end;

    // Hands both variables to a procedure that writes the values they hold.
    procedure ExtByVarSame()
    begin
        ExtWrite(ExtTextVal, ExtFlagVal, ExtTextVal, ExtFlagVal);
    end;

    // Hands both variables to a procedure that writes other values.
    procedure ExtByVarWrite(NewText: Text[30]; NewFlag: Boolean)
    begin
        ExtWrite(ExtTextVal, ExtFlagVal, NewText, NewFlag);
    end;

    procedure ExtEvaluate(FlagAsText: Text): Boolean
    begin
        exit(Evaluate(ExtFlagVal, FlagAsText));
    end;

    local procedure ExtReadOnly(var TextValue: Text[30]; var FlagValue: Boolean): Boolean
    begin
        exit(FlagValue and (TextValue <> ''));
    end;

    local procedure ExtWrite(var TextValue: Text[30]; var FlagValue: Boolean; NewText: Text[30]; NewFlag: Boolean)
    begin
        TextValue := NewText;
        FlagValue := NewFlag;
    end;

    var
        Log: Codeunit "RPT SVX Writer Log";
        ExtTextVal: Text[30];
        ExtFlagVal: Boolean;
}

report 88005 "RPT SVX WData"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(BaseTextCol; BaseTextVal) { }
            column(BaseFlagCol; BaseFlagVal) { }
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(BaseText; BaseTextVal) { ApplicationArea = All; Caption = 'Base text'; }
                    field(BaseFlag; BaseFlagVal) { ApplicationArea = All; Caption = 'Base flag'; }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('base OnPreReport text=' + BaseTextVal + ' flag=' + Format(BaseFlagVal, 0, 9));
    end;

    procedure SetBase(NewText: Text[30]; NewFlag: Boolean)
    begin
        BaseTextVal := NewText;
        BaseFlagVal := NewFlag;
    end;

    // Asks a builtin about the text and writes nothing.
    procedure BaseHas(Part: Text): Boolean
    begin
        exit(BaseTextVal.Contains(Part));
    end;

    // Hands both variables to a procedure with var parameters that writes nothing.
    procedure BaseByVarRead(): Boolean
    begin
        exit(BaseReadOnly(BaseTextVal, BaseFlagVal));
    end;

    // Hands both variables to a procedure that writes the values they hold.
    procedure BaseByVarSame()
    begin
        BaseWrite(BaseTextVal, BaseFlagVal, BaseTextVal, BaseFlagVal);
    end;

    // Hands both variables to a procedure that writes other values.
    procedure BaseByVarWrite(NewText: Text[30]; NewFlag: Boolean)
    begin
        BaseWrite(BaseTextVal, BaseFlagVal, NewText, NewFlag);
    end;

    procedure BaseEvaluate(FlagAsText: Text): Boolean
    begin
        exit(Evaluate(BaseFlagVal, FlagAsText));
    end;

    local procedure BaseReadOnly(var TextValue: Text[30]; var FlagValue: Boolean): Boolean
    begin
        exit(FlagValue and (TextValue <> ''));
    end;

    local procedure BaseWrite(var TextValue: Text[30]; var FlagValue: Boolean; NewText: Text[30]; NewFlag: Boolean)
    begin
        TextValue := NewText;
        FlagValue := NewFlag;
    end;

    var
        Log: Codeunit "RPT SVX Writer Log";
        BaseTextVal: Text[30];
        BaseFlagVal: Boolean;
}

reportextension 88007 "RPT SVX WData Ext" extends "RPT SVX WData"
{
    dataset
    {
        add(Row)
        {
            column(ExtTextCol; ExtTextVal) { }
            column(ExtFlagCol; ExtFlagVal) { }
        }
    }

    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtText; ExtTextVal) { ApplicationArea = All; Caption = 'Ext text'; }
                field(ExtFlag; ExtFlagVal) { ApplicationArea = All; Caption = 'Ext flag'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext OnPreReport text=' + ExtTextVal + ' flag=' + Format(ExtFlagVal, 0, 9));
    end;

    procedure SetExt(NewText: Text[30]; NewFlag: Boolean)
    begin
        ExtTextVal := NewText;
        ExtFlagVal := NewFlag;
    end;

    procedure SetExtWhen(NewText: Text[30]; NewFlag: Boolean)
    begin
        if NewText <> '' then
            ExtTextVal := NewText;
        if NewFlag then
            ExtFlagVal := true;
    end;

    // Asks a builtin about the text and writes nothing.
    procedure ExtHas(Part: Text): Boolean
    begin
        exit(ExtTextVal.Contains(Part));
    end;

    // Hands both variables to a procedure with var parameters that writes nothing.
    procedure ExtByVarRead(): Boolean
    begin
        exit(ExtReadOnly(ExtTextVal, ExtFlagVal));
    end;

    // Hands both variables to a procedure that writes the values they hold.
    procedure ExtByVarSame()
    begin
        ExtWrite(ExtTextVal, ExtFlagVal, ExtTextVal, ExtFlagVal);
    end;

    // Hands both variables to a procedure that writes other values.
    procedure ExtByVarWrite(NewText: Text[30]; NewFlag: Boolean)
    begin
        ExtWrite(ExtTextVal, ExtFlagVal, NewText, NewFlag);
    end;

    procedure ExtEvaluate(FlagAsText: Text): Boolean
    begin
        exit(Evaluate(ExtFlagVal, FlagAsText));
    end;

    local procedure ExtReadOnly(var TextValue: Text[30]; var FlagValue: Boolean): Boolean
    begin
        exit(FlagValue and (TextValue <> ''));
    end;

    local procedure ExtWrite(var TextValue: Text[30]; var FlagValue: Boolean; NewText: Text[30]; NewFlag: Boolean)
    begin
        TextValue := NewText;
        FlagValue := NewFlag;
    end;

    var
        Log: Codeunit "RPT SVX Writer Log";
        ExtTextVal: Text[30];
        ExtFlagVal: Boolean;
}

codeunit 87770 "RPT SVX Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

codeunit 87993 "RPT SVX Writer Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

codeunit 87782 "RPT SVX Types Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}
