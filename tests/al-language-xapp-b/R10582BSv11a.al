reportextension 74302 "RPT SV11 F B1" extends "RPT SV11 M2B3D1F2"
{
    dataset
    {
        add(Head)
        {
            column(B1Col; B1Value) { }
        }
        addlast(Head)
        {
            dataitem(B1Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(B1ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('B1:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('B1:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('B1:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('B1:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('B1:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('B1:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('B1:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(B1Field; B1FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'B1 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('B1:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('B1:rp close');
        end;
    }

    labels
    {
        B1Label = 'B1';
    }

    trigger OnPreReport()
    begin
        B1Value := 'B1';
        Log.Add('B1:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('B1:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        B1Value: Text;
        B1FieldValue: Boolean;
}
