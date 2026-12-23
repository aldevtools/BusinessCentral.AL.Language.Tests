reportextension 74307 "RPT SV11 C F2" extends "RPT SV11 M2B3D1F2"
{
    dataset
    {
        add(Head)
        {
            column(F2Col; F2Value) { }
        }
        addlast(Head)
        {
            dataitem(F2Item; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));

                column(F2ItemNo; Number) { }

                trigger OnAfterGetRecord()
                begin
                    Log.Add('F2:item row');
                end;
            }
        }
        modify(Head)
        {
            trigger OnBeforePreDataItem()
            begin
                Log.Add('F2:bpre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Log.Add('F2:apre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                Log.Add('F2:bagr');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('F2:aagr');
            end;

            trigger OnBeforePostDataItem()
            begin
                Log.Add('F2:bpost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Log.Add('F2:apost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addafter(BaseOption)
            {
                field(F2Field; F2FieldValue)
                {
                    ApplicationArea = All;
                    Caption = 'F2 field';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('F2:rp open');
        end;

        trigger OnClosePage()
        begin
            Log.Add('F2:rp close');
        end;
    }

    labels
    {
        F2Label = 'F2';
    }

    trigger OnPreReport()
    begin
        F2Value := 'F2';
        Log.Add('F2:pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('F2:post');
    end;

    var
        Log: Codeunit "RPT SV Log";
        F2Value: Text;
        F2FieldValue: Boolean;
}
