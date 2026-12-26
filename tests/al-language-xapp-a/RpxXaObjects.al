// App A objects of the request page cases. Tests: tests/al-language/reports/extensions/RpxExtRequestPageTwoApps.al
// local object: the reports and log codeunits are under test, one set per case. "RPX Row" stays empty.

table 74201 "RPX Row"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
    }
}

codeunit 74245 "RPX XL23"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74217 "RPX XR23"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL23";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74246 "RPX XL24"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74218 "RPX XR24"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL24";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74247 "RPX XL25"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74219 "RPX XR25"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL25";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74248 "RPX XL26"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74220 "RPX XR26"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL26";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74249 "RPX XL27"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74221 "RPX XR27"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL27";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74250 "RPX XL28"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74222 "RPX XR28"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL28";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74251 "RPX XL29"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74223 "RPX XR29"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL29";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74252 "RPX XL30"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74224 "RPX XR30"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
                field(OtherOpt; OtherOptValue)
                {
                    ApplicationArea = All;
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL30";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74254 "RPX XL31"
{
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74225 "RPX XR31"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL31";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74255 "RPX XL33"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74226 "RPX XR33"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL33";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

reportextension 74258 "RPX XC33" extends "RPX XR33"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CField; CValue) { }
            }
        }
    }
    var
        CValue: Boolean;
}

codeunit 74256 "RPX XL34"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74227 "RPX XR34"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL34";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74258 "RPX XL35"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74228 "RPX XR35"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnInit()
        begin
            Log.Add('base:init');
        end;
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('base:query');
            exit(true);
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL35";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74259 "RPX XL36"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74229 "RPX XR36"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
    }
    var
        Log: Codeunit "RPX XL36";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74261 "RPX XL37"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74230 "RPX XR37"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            BaseOptValue := true;
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL37";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74262 "RPX XL38"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74231 "RPX XR38"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        SourceTable = "RPX Row";
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL38";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74263 "RPX XL39"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74232 "RPX XR39"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        SaveValues = false;
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL39";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74264 "RPX XL40"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74233 "RPX XR40"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
                field(OtherOpt; OtherOptValue)
                {
                    ApplicationArea = All;
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL40";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74266 "RPX XL41"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74234 "RPX XR41"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(G)
                {
                    field(BaseOpt; BaseOptValue)
                    {
                        ApplicationArea = All;
                        Caption = 'Base';
                    }
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL41";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74267 "RPX XL42"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74235 "RPX XR42"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL42";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74268 "RPX XL43"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74236 "RPX XR43"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL43";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74269 "RPX XL44"
{
    SingleInstance = true;
    var
        L: Text;
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74237 "RPX XR44"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL44";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}

codeunit 74270 "RPX XL45"
{
    SingleInstance = true;
    var
        L: Text;
        [NonDebuggable]
    procedure Add(E: Text)
    begin
        L += E + ';';
    end;
    procedure Take(): Text
    var
        R: Text;
    begin
        R := L;
        L := '';
        exit(R);
    end;
}

report 74238 "RPX XR45"
{
    dataset
    {
        dataitem(Row; "RPX Row") { }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOpt; BaseOptValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('base:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('base:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL45";
        BaseOptValue: Boolean;
        OtherOptValue: Boolean;
}
