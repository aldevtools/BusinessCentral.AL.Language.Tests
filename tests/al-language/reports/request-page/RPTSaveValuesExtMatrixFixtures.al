// Fixtures of codeunit 87949: reports with SaveValues = true whose request page has fields of one, two or three report extensions, an extension on a report
// of another app (report 79960, AL Language XApp A), a page whose OnValidate triggers write extension variables, and reports that only one test each runs,
// so that nothing is stored for them before that test.
// local object: the reports and their extensions are under test, and the stored values are kept per report.
report 87933 "RPT SVX Two"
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
        Log: Codeunit "RPT SVX Matrix Log";
        BaseTextVal: Text[30];
}

reportextension 87934 "RPT SVX Two Ext A" extends "RPT SVX Two"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtTextA; ExtTextA) { ApplicationArea = All; Caption = 'Ext text A'; }
                field(ExtIntA; ExtIntA) { ApplicationArea = All; Caption = 'Ext int A'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext A OnPreReport text=' + ExtTextA + ' int=' + Format(ExtIntA, 0, 9));
    end;

    var
        Log: Codeunit "RPT SVX Matrix Log";
        ExtTextA: Text[30];
        ExtIntA: Integer;
}

reportextension 87935 "RPT SVX Two Ext B" extends "RPT SVX Two"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtTextB; ExtTextB) { ApplicationArea = All; Caption = 'Ext text B'; }
                field(ExtIntB; ExtIntB) { ApplicationArea = All; Caption = 'Ext int B'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext B OnPreReport text=' + ExtTextB + ' int=' + Format(ExtIntB, 0, 9));
    end;

    var
        Log: Codeunit "RPT SVX Matrix Log";
        ExtTextB: Text[30];
        ExtIntB: Integer;
}

report 87936 "RPT SVX Three"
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
        Log: Codeunit "RPT SVX Matrix Log";
        BaseTextVal: Text[30];
}

reportextension 87937 "RPT SVX Three Ext A" extends "RPT SVX Three"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtTextA; ExtTextA) { ApplicationArea = All; Caption = 'Ext text A'; }
                field(ExtIntA; ExtIntA) { ApplicationArea = All; Caption = 'Ext int A'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext A OnPreReport text=' + ExtTextA + ' int=' + Format(ExtIntA, 0, 9));
    end;

    var
        Log: Codeunit "RPT SVX Matrix Log";
        ExtTextA: Text[30];
        ExtIntA: Integer;
}

reportextension 87938 "RPT SVX Three Ext B" extends "RPT SVX Three"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtTextB; ExtTextB) { ApplicationArea = All; Caption = 'Ext text B'; }
                field(ExtIntB; ExtIntB) { ApplicationArea = All; Caption = 'Ext int B'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext B OnPreReport text=' + ExtTextB + ' int=' + Format(ExtIntB, 0, 9));
    end;

    var
        Log: Codeunit "RPT SVX Matrix Log";
        ExtTextB: Text[30];
        ExtIntB: Integer;
}

reportextension 87939 "RPT SVX Three Ext C" extends "RPT SVX Three"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtTextC; ExtTextC) { ApplicationArea = All; Caption = 'Ext text C'; }
                field(ExtIntC; ExtIntC) { ApplicationArea = All; Caption = 'Ext int C'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext C OnPreReport text=' + ExtTextC + ' int=' + Format(ExtIntC, 0, 9));
    end;

    var
        Log: Codeunit "RPT SVX Matrix Log";
        ExtTextC: Text[30];
        ExtIntC: Integer;
}

reportextension 87940 "RPT SVX Dep Ext" extends "XA SVX Dep"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtTextD; ExtTextD) { ApplicationArea = All; Caption = 'Ext text D'; }
                field(ExtIntD; ExtIntD) { ApplicationArea = All; Caption = 'Ext int D'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext D OnPreReport text=' + ExtTextD + ' int=' + Format(ExtIntD, 0, 9));
    end;

    var
        Log: Codeunit "RPT SVX Matrix Log";
        ExtTextD: Text[30];
        ExtIntD: Integer;
}

report 87941 "RPT SVX Instance"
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
        Log: Codeunit "RPT SVX Matrix Log";
        BaseTextVal: Text[30];
}

reportextension 87942 "RPT SVX Instance Ext" extends "RPT SVX Instance"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtText; ExtText) { ApplicationArea = All; Caption = 'Ext text'; }
                field(ExtTrig; ExtTrig)
                {
                    ApplicationArea = All;
                    Caption = 'Ext trig';

                    trigger OnValidate()
                    begin
                        WriteByProcedure('byproc' + Format(ExtTrig, 0, 9));
                    end;
                }
                field(ExtDirect; ExtDirect)
                {
                    ApplicationArea = All;
                    Caption = 'Ext direct';

                    trigger OnValidate()
                    begin
                        ExtNote := 'direct';
                    end;
                }
                field(ExtNote; ExtNote) { ApplicationArea = All; Caption = 'Ext note'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext OnPreReport text=' + ExtText + ' trig=' + Format(ExtTrig, 0, 9) + ' direct=' + Format(ExtDirect, 0, 9) + ' note=' + ExtNote + ' hidden=' + ExtHidden);
    end;

    procedure SetByCaller(NewText: Text[30])
    begin
        ExtText := NewText;
        ExtHidden := NewText;
    end;

    local procedure WriteByProcedure(NewText: Text[30])
    begin
        ExtText := NewText;
        ExtHidden := NewText;
    end;

    var
        Log: Codeunit "RPT SVX Matrix Log";
        ExtText: Text[30];
        ExtTrig: Integer;
        ExtDirect: Boolean;
        ExtNote: Text[30];
        ExtHidden: Text[30];
}

report 87943 "RPT SVX Fresh Raise"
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
        Log: Codeunit "RPT SVX Matrix Log";
        BaseTextVal: Text[30];
}

reportextension 87944 "RPT SVX Fresh Raise Ext" extends "RPT SVX Fresh Raise"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtTextF; ExtTextF) { ApplicationArea = All; Caption = 'Ext text F'; }
                field(ExtIntF; ExtIntF) { ApplicationArea = All; Caption = 'Ext int F'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext F OnPreReport text=' + ExtTextF + ' int=' + Format(ExtIntF, 0, 9));
    end;

    procedure SetName(NewName: Text[30])
    begin
        ExtTextF := NewName;
    end;

    procedure SetQty(NewQty: Integer)
    begin
        ExtIntF := NewQty;
    end;

    var
        Log: Codeunit "RPT SVX Matrix Log";
        ExtTextF: Text[30];
        ExtIntF: Integer;
}

report 87945 "RPT SVX Fresh NoAction"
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
        Log: Codeunit "RPT SVX Matrix Log";
        BaseTextVal: Text[30];
}

reportextension 87946 "RPT SVX Fresh NoAction Ext" extends "RPT SVX Fresh NoAction"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtTextF; ExtTextF) { ApplicationArea = All; Caption = 'Ext text F'; }
                field(ExtIntF; ExtIntF) { ApplicationArea = All; Caption = 'Ext int F'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext F OnPreReport text=' + ExtTextF + ' int=' + Format(ExtIntF, 0, 9));
    end;

    procedure SetName(NewName: Text[30])
    begin
        ExtTextF := NewName;
    end;

    procedure SetQty(NewQty: Integer)
    begin
        ExtIntF := NewQty;
    end;

    var
        Log: Codeunit "RPT SVX Matrix Log";
        ExtTextF: Text[30];
        ExtIntF: Integer;
}

report 87947 "RPT SVX Fresh Caller"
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
        Log: Codeunit "RPT SVX Matrix Log";
        BaseTextVal: Text[30];
}

reportextension 87948 "RPT SVX Fresh Caller Ext" extends "RPT SVX Fresh Caller"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(ExtTextF; ExtTextF) { ApplicationArea = All; Caption = 'Ext text F'; }
                field(ExtIntF; ExtIntF) { ApplicationArea = All; Caption = 'Ext int F'; }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('ext F OnPreReport text=' + ExtTextF + ' int=' + Format(ExtIntF, 0, 9));
    end;

    procedure SetName(NewName: Text[30])
    begin
        ExtTextF := NewName;
    end;

    procedure SetQty(NewQty: Integer)
    begin
        ExtIntF := NewQty;
    end;

    var
        Log: Codeunit "RPT SVX Matrix Log";
        ExtTextF: Text[30];
        ExtIntF: Integer;
}

codeunit 87932 "RPT SVX Matrix Log"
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
