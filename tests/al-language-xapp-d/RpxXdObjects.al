// App D report extensions of the request page cases. Tests: tests/al-language/reports/extensions/RpxExtRequestPageTwoApps.al

reportextension 74228 "RPX XE23 D" extends "RPX XR23"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
    }
    var
        Log: Codeunit "RPX XL23";
        DValue: Boolean;
}

reportextension 74234 "RPX XE24 D" extends "RPX XR24"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(true);
        end;
    }
    var
        Log: Codeunit "RPX XL24";
        DValue: Boolean;
}

reportextension 74236 "RPX XE25 D" extends "RPX XR25"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            DValue := true;
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL25";
        DValue: Boolean;
}

reportextension 74238 "RPX XE26 D" extends "RPX XR26"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
            Log.Add('again');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL26";
        DValue: Boolean;
}

reportextension 74245 "RPX XE27 D" extends "RPX XR27"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        var
            X: Integer;
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL27";
        DValue: Boolean;
}

reportextension 74247 "RPX XE28 D" extends "RPX XR28"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                    trigger OnValidate()
                    begin
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL28";
        DValue: Boolean;
}

reportextension 74249 "RPX XE29 D" extends "RPX XR29"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                    Visible = true;
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL29";
        DValue: Boolean;
}

reportextension 74255 "RPX XE30 D" extends "RPX XR30"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(OtherOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL30";
        DValue: Boolean;
}

reportextension 74257 "RPX XE31 D" extends "RPX XR31"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL31";
        DValue: Boolean;
}

reportextension 74264 "RPX XE33 D" extends "RPX XR33"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL33";
        DValue: Boolean;
}

reportextension 74266 "RPX XE34 D" extends "RPX XR34"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL34";
        DValue: Boolean;
}

reportextension 74268 "RPX XE35 D" extends "RPX XR35"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL35";
        DValue: Boolean;
}

reportextension 74275 "RPX XE36 D" extends "RPX XR36"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL36";
        DValue: Boolean;
}

reportextension 74277 "RPX XE37 D" extends "RPX XR37"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL37";
        DValue: Boolean;
}

reportextension 74279 "RPX XE38 D" extends "RPX XR38"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL38";
        DValue: Boolean;
}

reportextension 74286 "RPX XE39 D" extends "RPX XR39"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL39";
        DValue: Boolean;
}

reportextension 74288 "RPX XE40 D" extends "RPX XR40"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL40";
        DValue: Boolean;
}

reportextension 74295 "RPX XE41 D" extends "RPX XR41"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL41";
        DValue: Boolean;
}

reportextension 74297 "RPX XE42 D" extends "RPX XR42"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL42";
        DValue: Boolean;
}

reportextension 74299 "RPX XE43 D" extends "RPX XR43"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL43";
        DValue: Integer;
}

reportextension 74309 "RPX XE44 D" extends "RPX XR44"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL44";
        DValue: Text[30];
}

reportextension 74314 "RPX XE45 D" extends "RPX XR45"
{
    dataset
    {
        modify(Row)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('D:pre');
            end;
        }
    }
    requestpage
    {
        layout
        {
            addafter(BaseOpt)
            {
                field(DField; DValue)
                {
                    ApplicationArea = All;
                    Caption = 'D';
                }
            }
        }
        trigger OnOpenPage()
        begin
            Log.Add('D:rp open');
        end;
        trigger OnClosePage()
        begin
            Log.Add('D:rp close');
        end;
    }
    var
        Log: Codeunit "RPX XL45";
        DValue: Boolean;
}
