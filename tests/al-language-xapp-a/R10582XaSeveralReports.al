// Cross-app fixture for the probe of al-runner issue 10582: reports extended by several report extensions per app.
// Report 70720 + k is extended by the apps named in its code (M = AL Language XApp M, B, D, F = XApp B, D, F; A = this app,
// which then also holds extensions). The apps B, D, F and M depend on this app only and not on each other, so no
// dependency path orders their report extensions. Each extension adds a column, a data item (addlast), the six modify()
// triggers of the first data item, a request page field after BaseOption with OnOpenPage and OnClosePage, a label,
// OnPreReport and OnPostReport, and writes '<app><n>:<trigger>' to the log (n counts the extensions of the app by object id).
// Tests: tests/al-language/reports/extensions/SeveralExtensionsOrder.al.

codeunit 70750 "RPT SV Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;
}

report 70720 "RPT SV01 M2B1"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}

report 70721 "RPT SV02 B1F2"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}

report 70722 "RPT SV03 M1D3"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}

report 70723 "RPT SV04 B3F1"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}

report 70724 "RPT SV05 M2F3"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}

report 70725 "RPT SV06 M2B1D1"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}

report 70726 "RPT SV07 B1D2F1"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}

report 70727 "RPT SV08 M1D1F3"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}

report 70728 "RPT SV09 M3B1F1"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}

report 70729 "RPT SV10 M2D1F2"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}

report 70730 "RPT SV11 M2B3D1F2"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}

report 70731 "RPT SV12 A2B1"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}

report 70732 "RPT SV13 A2B2D1"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            column(HeadNo; Number) { }

            trigger OnPreDataItem()
            begin
                Log.Add('base:pre data item');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base:row');
            end;

            trigger OnPostDataItem()
            begin
                Log.Add('base:post data item');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(BaseOption; BaseOptionValue)
                {
                    ApplicationArea = All;
                    Caption = 'Base option';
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

    labels
    {
        BaseLabel = 'Base';
    }

    trigger OnPreReport()
    begin
        Log.Add('base:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        BaseOptionValue: Boolean;
}
