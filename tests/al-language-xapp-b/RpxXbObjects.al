// App B report extensions of the request page cases. Tests: tests/al-language/reports/extensions/RpxExtRequestPageTwoApps.al

reportextension 74227 "RPX XE23 B" extends "RPX XR23"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
    }
    var
        Log: Codeunit "RPX XL23";
        BValue: Boolean;
}

reportextension 74229 "RPX XE24 B" extends "RPX XR24"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(true);
        end;
    }
    var
        Log: Codeunit "RPX XL24";
        BValue: Boolean;
}

reportextension 74235 "RPX XE25 B" extends "RPX XR25"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            BValue := true;
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL25";
        BValue: Boolean;
}

reportextension 74237 "RPX XE26 B" extends "RPX XR26"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
            Log.Add('again');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL26";
        BValue: Boolean;
}

reportextension 74239 "RPX XE27 B" extends "RPX XR27"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        var
            X: Integer;
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL27";
        BValue: Boolean;
}

reportextension 74246 "RPX XE28 B" extends "RPX XR28"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                    trigger OnValidate()
                    begin
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL28";
        BValue: Boolean;
}

reportextension 74248 "RPX XE29 B" extends "RPX XR29"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                    Visible = true;
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL29";
        BValue: Boolean;
}

reportextension 74254 "RPX XE30 B" extends "RPX XR30"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL30";
        BValue: Boolean;
}

reportextension 74256 "RPX XE31 B" extends "RPX XR31"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL31";
        BValue: Boolean;
}

reportextension 74259 "RPX XE33 B" extends "RPX XR33"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL33";
        BValue: Boolean;
}

reportextension 74265 "RPX XE34 B" extends "RPX XR34"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL34";
        BValue: Boolean;
}

reportextension 74267 "RPX XE35 B" extends "RPX XR35"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL35";
        BValue: Boolean;
}

reportextension 74269 "RPX XE36 B" extends "RPX XR36"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL36";
        BValue: Boolean;
}

reportextension 74276 "RPX XE37 B" extends "RPX XR37"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL37";
        BValue: Boolean;
}

reportextension 74278 "RPX XE38 B" extends "RPX XR38"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL38";
        BValue: Boolean;
}

reportextension 74285 "RPX XE39 B" extends "RPX XR39"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL39";
        BValue: Boolean;
}

reportextension 74287 "RPX XE40 B" extends "RPX XR40"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL40";
        BValue: Boolean;
}

reportextension 74289 "RPX XE41 B" extends "RPX XR41"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL41";
        BValue: Boolean;
}

reportextension 74296 "RPX XE42 B" extends "RPX XR42"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL42";
        BValue: Boolean;
}

reportextension 74298 "RPX XE43 B" extends "RPX XR43"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL43";
        BValue: Integer;
}

reportextension 74308 "RPX XE44 B" extends "RPX XR44"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL44";
        BValue: Text[30];
}

reportextension 74313 "RPX XE45 B" extends "RPX XR45"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(BField; BValue)
                {
                    ApplicationArea = All;
                    Caption = 'B';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('B:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('B:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL45";
        BValue: Boolean;
}
