// Objects of RpcRequestPageAssistEdit.al. Report "RPC Qabc": a = 1 when the report's request page declares OnAfterGetCurrRecord;
// b = N (no extension), O (an extension without OnAfterGetCurrRecord) or G (an extension with it); c = 1 when the request
// page has a source table.
// Scope: in-scope

table 62055 "RPC Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

report 62060 "RPC Q0N0"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;

                    trigger OnLookup(var T: Text): Boolean
                    begin
                        L.Add('lookup');
                        exit(false);
                    end;

                    trigger OnDrillDown()
                    begin
                        L.Add('drill');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

report 62061 "RPC Q0N1"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        SourceTable = "RPC Src";

        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;

                    trigger OnLookup(var T: Text): Boolean
                    begin
                        L.Add('lookup');
                        exit(false);
                    end;

                    trigger OnDrillDown()
                    begin
                        L.Add('drill');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

report 62062 "RPC Q0O0"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;

                    trigger OnLookup(var T: Text): Boolean
                    begin
                        L.Add('lookup');
                        exit(false);
                    end;

                    trigger OnDrillDown()
                    begin
                        L.Add('drill');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

report 62063 "RPC Q0O1"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        SourceTable = "RPC Src";

        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;

                    trigger OnLookup(var T: Text): Boolean
                    begin
                        L.Add('lookup');
                        exit(false);
                    end;

                    trigger OnDrillDown()
                    begin
                        L.Add('drill');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

report 62064 "RPC Q0G0"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;

                    trigger OnLookup(var T: Text): Boolean
                    begin
                        L.Add('lookup');
                        exit(false);
                    end;

                    trigger OnDrillDown()
                    begin
                        L.Add('drill');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

report 62065 "RPC Q0G1"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        SourceTable = "RPC Src";

        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;

                    trigger OnLookup(var T: Text): Boolean
                    begin
                        L.Add('lookup');
                        exit(false);
                    end;

                    trigger OnDrillDown()
                    begin
                        L.Add('drill');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

report 62066 "RPC Q1N0"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;

                    trigger OnLookup(var T: Text): Boolean
                    begin
                        L.Add('lookup');
                        exit(false);
                    end;

                    trigger OnDrillDown()
                    begin
                        L.Add('drill');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            L.Add('bag');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

report 62067 "RPC Q1N1"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        SourceTable = "RPC Src";

        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;

                    trigger OnLookup(var T: Text): Boolean
                    begin
                        L.Add('lookup');
                        exit(false);
                    end;

                    trigger OnDrillDown()
                    begin
                        L.Add('drill');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            L.Add('bag');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

report 62068 "RPC Q1O0"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;

                    trigger OnLookup(var T: Text): Boolean
                    begin
                        L.Add('lookup');
                        exit(false);
                    end;

                    trigger OnDrillDown()
                    begin
                        L.Add('drill');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            L.Add('bag');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

report 62069 "RPC Q1O1"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        SourceTable = "RPC Src";

        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;

                    trigger OnLookup(var T: Text): Boolean
                    begin
                        L.Add('lookup');
                        exit(false);
                    end;

                    trigger OnDrillDown()
                    begin
                        L.Add('drill');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            L.Add('bag');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

report 62070 "RPC Q1G0"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;

                    trigger OnLookup(var T: Text): Boolean
                    begin
                        L.Add('lookup');
                        exit(false);
                    end;

                    trigger OnDrillDown()
                    begin
                        L.Add('drill');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            L.Add('bag');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

report 62071 "RPC Q1G1"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        SourceTable = "RPC Src";

        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;

                    trigger OnLookup(var T: Text): Boolean
                    begin
                        L.Add('lookup');
                        exit(false);
                    end;

                    trigger OnDrillDown()
                    begin
                        L.Add('drill');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            L.Add('bag');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

reportextension 62060 "RPC F0O0" extends "RPC Q0O0"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                EL.Add('erow');
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add('eopen');
        end;
    }

    var
        EL: Codeunit "RPC Log";
}

reportextension 62061 "RPC F0O1" extends "RPC Q0O1"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                EL.Add('erow');
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add('eopen');
        end;
    }

    var
        EL: Codeunit "RPC Log";
}

reportextension 62062 "RPC F0G0" extends "RPC Q0G0"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                EL.Add('erow');
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add('eopen');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            EL.Add('eag');
        end;
    }

    var
        EL: Codeunit "RPC Log";
}

reportextension 62063 "RPC F0G1" extends "RPC Q0G1"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                EL.Add('erow');
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add('eopen');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            EL.Add('eag');
        end;
    }

    var
        EL: Codeunit "RPC Log";
}

reportextension 62064 "RPC F1O0" extends "RPC Q1O0"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                EL.Add('erow');
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add('eopen');
        end;
    }

    var
        EL: Codeunit "RPC Log";
}

reportextension 62065 "RPC F1O1" extends "RPC Q1O1"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                EL.Add('erow');
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add('eopen');
        end;
    }

    var
        EL: Codeunit "RPC Log";
}

reportextension 62066 "RPC F1G0" extends "RPC Q1G0"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                EL.Add('erow');
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add('eopen');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            EL.Add('eag');
        end;
    }

    var
        EL: Codeunit "RPC Log";
}

reportextension 62067 "RPC F1G1" extends "RPC Q1G1"
{
    dataset
    {
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                EL.Add('erow');
            end;
        }
    }

    requestpage
    {
        trigger OnOpenPage()
        begin
            EL.Add('eopen');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            EL.Add('eag');
        end;
    }

    var
        EL: Codeunit "RPC Log";
}

// b = A: an extension whose request page only adds a control; b = B: an extension without a request page.
report 62072 "RPC Q1A0"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            L.Add('bag');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

reportextension 62072 "RPC F1A0" extends "RPC Q1A0"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(ExtF; ExtVal)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        ExtVal: Text[20];
}

report 62073 "RPC Q1B0"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Val)
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        L.Add('assist');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            L.Add('bopen');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            L.Add('bag');
        end;
    }

    var
        L: Codeunit "RPC Log";
        Val: Text[20];
}

reportextension 62073 "RPC F1B0" extends "RPC Q1B0"
{
    trigger OnPreReport()
    begin
    end;
}
