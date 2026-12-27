reportextension 74301 "RPT SV11 A M2" extends "RPT SV11 M2B3D1F2"
{
    dataset
    {
        add(Head)
        {
            column(M2Col; M2Value) { }
        }
        addlast(Head)
        {
            dataitem(M2Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(M2ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('M2:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('M2:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('M2:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('M2:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('M2:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('M2:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('M2:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(M2Field; M2FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'M2 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('M2:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('M2:rp close');
        end;
    }

    labels
    {
        M2Label = 'M2';
    }

    trigger OnPreReport()
    begin
        M2Value := 'M2';
        Log.Add('M2:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('M2:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        M2Value: Text;
        M2FieldValue: Boolean;
}
