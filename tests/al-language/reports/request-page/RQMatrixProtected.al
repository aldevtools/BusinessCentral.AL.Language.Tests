// Probe (al-runner issue 11500): the request page matrix, a protected request page variable with report extensions.
// Scope: in-scope
// Fixtures used: SH Trace (codeunit 53001); own objects 94340 - 94375
// BC versions: 27, 28, 29

report 94350 "LT RQM D1"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94343 "LT RQM D1 X1" extends "LT RQM D1"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }
}

report 94351 "LT RQM D2"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94344 "LT RQM D2 X1" extends "LT RQM D2"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('x1pre');
    end;
}

report 94352 "LT RQM D3"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
                field(CZ; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94345 "LT RQM D3 X1" extends "LT RQM D3"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }
}

report 94353 "LT RQM D4"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
                field(CZ; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94346 "LT RQM D4 X1" extends "LT RQM D4"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('x1pre');
    end;
}

report 94354 "LT RQM D5"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94347 "LT RQM D5 X1" extends "LT RQM D5"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }
}

reportextension 94348 "LT RQM D5 X2" extends "LT RQM D5"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX2; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x2close z=' + Z);
        end;
    }
}

report 94355 "LT RQM D6"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94349 "LT RQM D6 X1" extends "LT RQM D6"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('x1pre');
    end;
}

reportextension 94350 "LT RQM D6 X2" extends "LT RQM D6"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX2; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x2close z=' + Z);
        end;
    }
}

report 94356 "LT RQM D7"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
                field(CZ; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94351 "LT RQM D7 X1" extends "LT RQM D7"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }
}

reportextension 94352 "LT RQM D7 X2" extends "LT RQM D7"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX2; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x2close z=' + Z);
        end;
    }
}

report 94357 "LT RQM D8"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
                field(CZ; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94353 "LT RQM D8 X1" extends "LT RQM D8"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('x1pre');
    end;
}

reportextension 94354 "LT RQM D8 X2" extends "LT RQM D8"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX2; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x2close z=' + Z);
        end;
    }
}

report 94358 "LT RQM D9"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
                field(CZ; Z)
                {
                    ApplicationArea = All;
                }
                field(CZ2; Z)
                {
                    ApplicationArea = All;
                }
                field(COwn2; Own)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

report 94359 "LT RQM D10"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94355 "LT RQM D10 X1" extends "LT RQM D10"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
                field(CX1b; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }
}

report 94360 "LT RQM D11"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
                field(CZ; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94356 "LT RQM D11 X1" extends "LT RQM D11"
{
    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }
}

report 94361 "LT RQM D12"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94358 "LT RQM D12 X2" extends "LT RQM D12"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX2; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x2close z=' + Z);
        end;
    }
}

reportextension 94357 "LT RQM D12 X1" extends "LT RQM D12"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }
}

report 94362 "LT RQM D13"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
                field(CZ; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94359 "LT RQM D13 X1" extends "LT RQM D13"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

report 94363 "LT RQM D14"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94360 "LT RQM D14 X1" extends "LT RQM D14"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

reportextension 94361 "LT RQM D14 X2" extends "LT RQM D14"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX2; Z)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

report 94364 "LT RQM D15"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
                field(CZ; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.PK := 'A';
            Rec.N3 := 'n0';
            Rec.Insert();
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94362 "LT RQM D15 X1" extends "LT RQM D15"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }
}

report 94365 "LT RQM D16"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
                field(CZ; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94363 "LT RQM D16 X1" extends "LT RQM D16"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }
}

report 94366 "LT RQM D17"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQM Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(COwn; Own)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Own: Text;

        protected var
            Z: Text;

        trigger OnOpenPage()
        begin
            Own := 'own';
            Z := 'z0';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            G := Z;
            Trace.Add('close z=' + Z + ' own=' + Own);
        end;
    }

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('run z=' + G);
    end;

    var
        G: Text;
}

reportextension 94364 "LT RQM D17 X1" extends "LT RQM D17"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX1; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x1close z=' + Z);
        end;
    }
}

reportextension 94365 "LT RQM D17 X2" extends "LT RQM D17"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(CX2; Z)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('x2close z=' + Z);
        end;
    }
}

codeunit 94343 "LT RQM Protected Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Trace: Codeunit "SH Trace";
        Mode: Text;
        Opens: Integer;

    [Test]
    [HandlerFunctions('H_D1')]
    procedure D1Read()
    begin
        Trace.Reset();
        Mode := 'D1Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D1");
        AssertTrace('CX1=z0;close z=z0 own=own;x1close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D1')]
    procedure D1WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D1WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D1");
        AssertTrace('set CX1 ok;CX1=wCX1;close z=wCX1 own=own;x1close z=wCX1;run z=wCX1;');
    end;

    [Test]
    [HandlerFunctions('H_D2')]
    procedure D2Read()
    begin
        Trace.Reset();
        Mode := 'D2Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D2");
        AssertTrace('CX1=z0;close z=z0 own=own;x1close z=z0;run z=z0;x1pre;');
    end;

    [Test]
    [HandlerFunctions('H_D2')]
    procedure D2WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D2WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D2");
        AssertTrace('set CX1 ok;CX1=wCX1;close z=wCX1 own=own;x1close z=wCX1;run z=wCX1;x1pre;');
    end;

    [Test]
    [HandlerFunctions('H_D3')]
    procedure D3Read()
    begin
        Trace.Reset();
        Mode := 'D3Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D3");
        AssertTrace('CZ=z0;CX1=z0;close z=z0 own=own;x1close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D3')]
    procedure D3WriteCZ()
    begin
        Trace.Reset();
        Mode := 'D3WriteCZ';
        Opens := 0;
        Report.Run(Report::"LT RQM D3");
        AssertTrace('set CZ ok;CZ=wCZ;CX1=wCZ;close z=wCZ own=own;x1close z=wCZ;run z=wCZ;');
    end;

    [Test]
    [HandlerFunctions('H_D3')]
    procedure D3WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D3WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D3");
        AssertTrace('set CX1 ok;CZ=z0;CX1=z0;close z=z0 own=own;x1close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D3')]
    procedure D3WriteAll()
    begin
        Trace.Reset();
        Mode := 'D3WriteAll';
        Opens := 0;
        Report.Run(Report::"LT RQM D3");
        AssertTrace('set CZ ok;CZ=wCZ;CX1=wCZ;set CX1 ok;CZ=wCZ;CX1=wCZ;close z=wCZ own=own;x1close z=wCZ;run z=wCZ;');
    end;

    [Test]
    [HandlerFunctions('H_D4')]
    procedure D4Read()
    begin
        Trace.Reset();
        Mode := 'D4Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D4");
        AssertTrace('CZ=z0;CX1=z0;close z=z0 own=own;x1close z=z0;run z=z0;x1pre;');
    end;

    [Test]
    [HandlerFunctions('H_D4')]
    procedure D4WriteCZ()
    begin
        Trace.Reset();
        Mode := 'D4WriteCZ';
        Opens := 0;
        Report.Run(Report::"LT RQM D4");
        AssertTrace('set CZ ok;CZ=wCZ;CX1=wCZ;close z=wCZ own=own;x1close z=wCZ;run z=wCZ;x1pre;');
    end;

    [Test]
    [HandlerFunctions('H_D4')]
    procedure D4WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D4WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D4");
        AssertTrace('set CX1 ok;CZ=z0;CX1=z0;close z=z0 own=own;x1close z=z0;run z=z0;x1pre;');
    end;

    [Test]
    [HandlerFunctions('H_D5')]
    procedure D5Read()
    begin
        Trace.Reset();
        Mode := 'D5Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D5");
        AssertTrace('CX1=z0;CX2=z0;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D5')]
    procedure D5WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D5WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D5");
        AssertTrace('set CX1 ok;CX1=wCX1;CX2=wCX1;close z=wCX1 own=own;x1close z=wCX1;x2close z=wCX1;run z=wCX1;');
    end;

    [Test]
    [HandlerFunctions('H_D5')]
    procedure D5WriteCX2()
    begin
        Trace.Reset();
        Mode := 'D5WriteCX2';
        Opens := 0;
        Report.Run(Report::"LT RQM D5");
        AssertTrace('set CX2 ok;CX1=z0;CX2=z0;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D5')]
    procedure D5WriteAll()
    begin
        Trace.Reset();
        Mode := 'D5WriteAll';
        Opens := 0;
        Report.Run(Report::"LT RQM D5");
        AssertTrace('set CX1 ok;CX1=wCX1;CX2=wCX1;set CX2 ok;CX1=wCX1;CX2=wCX1;close z=wCX1 own=own;x1close z=wCX1;x2close z=wCX1;run z=wCX1;');
    end;

    [Test]
    [HandlerFunctions('H_D6')]
    procedure D6Read()
    begin
        Trace.Reset();
        Mode := 'D6Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D6");
        AssertTrace('CX1=z0;CX2=z0;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;x1pre;');
    end;

    [Test]
    [HandlerFunctions('H_D6')]
    procedure D6WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D6WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D6");
        AssertTrace('set CX1 ok;CX1=wCX1;CX2=wCX1;close z=wCX1 own=own;x1close z=wCX1;x2close z=wCX1;run z=wCX1;x1pre;');
    end;

    [Test]
    [HandlerFunctions('H_D6')]
    procedure D6WriteCX2()
    begin
        Trace.Reset();
        Mode := 'D6WriteCX2';
        Opens := 0;
        Report.Run(Report::"LT RQM D6");
        AssertTrace('set CX2 ok;CX1=z0;CX2=z0;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;x1pre;');
    end;

    [Test]
    [HandlerFunctions('H_D7')]
    procedure D7Read()
    begin
        Trace.Reset();
        Mode := 'D7Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D7");
        AssertTrace('CZ=z0;CX1=z0;CX2=z0;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D7')]
    procedure D7WriteCZ()
    begin
        Trace.Reset();
        Mode := 'D7WriteCZ';
        Opens := 0;
        Report.Run(Report::"LT RQM D7");
        AssertTrace('set CZ ok;CZ=wCZ;CX1=wCZ;CX2=wCZ;close z=wCZ own=own;x1close z=wCZ;x2close z=wCZ;run z=wCZ;');
    end;

    [Test]
    [HandlerFunctions('H_D7')]
    procedure D7WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D7WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D7");
        AssertTrace('set CX1 ok;CZ=z0;CX1=z0;CX2=z0;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D7')]
    procedure D7WriteCX2()
    begin
        Trace.Reset();
        Mode := 'D7WriteCX2';
        Opens := 0;
        Report.Run(Report::"LT RQM D7");
        AssertTrace('set CX2 ok;CZ=z0;CX1=z0;CX2=z0;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D7')]
    procedure D7WriteAll()
    begin
        Trace.Reset();
        Mode := 'D7WriteAll';
        Opens := 0;
        Report.Run(Report::"LT RQM D7");
        AssertTrace('set CZ ok;CZ=wCZ;CX1=wCZ;CX2=wCZ;set CX1 ok;CZ=wCZ;CX1=wCZ;CX2=wCZ;set CX2 ok;CZ=wCZ;CX1=wCZ;CX2=wCZ;close z=wCZ own=own;x1close z=wCZ;x2close z=wCZ;run z=wCZ;');
    end;

    [Test]
    [HandlerFunctions('H_D8')]
    procedure D8Read()
    begin
        Trace.Reset();
        Mode := 'D8Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D8");
        AssertTrace('CZ=z0;CX1=z0;CX2=z0;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;x1pre;');
    end;

    [Test]
    [HandlerFunctions('H_D8')]
    procedure D8WriteCZ()
    begin
        Trace.Reset();
        Mode := 'D8WriteCZ';
        Opens := 0;
        Report.Run(Report::"LT RQM D8");
        AssertTrace('set CZ ok;CZ=wCZ;CX1=wCZ;CX2=wCZ;close z=wCZ own=own;x1close z=wCZ;x2close z=wCZ;run z=wCZ;x1pre;');
    end;

    [Test]
    [HandlerFunctions('H_D8')]
    procedure D8WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D8WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D8");
        AssertTrace('set CX1 ok;CZ=z0;CX1=z0;CX2=z0;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;x1pre;');
    end;

    [Test]
    [HandlerFunctions('H_D8')]
    procedure D8WriteCX2()
    begin
        Trace.Reset();
        Mode := 'D8WriteCX2';
        Opens := 0;
        Report.Run(Report::"LT RQM D8");
        AssertTrace('set CX2 ok;CZ=z0;CX1=z0;CX2=z0;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;x1pre;');
    end;

    [Test]
    [HandlerFunctions('H_D9')]
    procedure D9Read()
    begin
        Trace.Reset();
        Mode := 'D9Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D9");
        AssertTrace('CZ=z0;CZ2=z0;COwn=own;COwn2=own;close z=z0 own=own;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D9')]
    procedure D9WriteCZ()
    begin
        Trace.Reset();
        Mode := 'D9WriteCZ';
        Opens := 0;
        Report.Run(Report::"LT RQM D9");
        AssertTrace('set CZ ok;CZ=wCZ;CZ2=wCZ;COwn=own;COwn2=own;close z=wCZ own=own;run z=wCZ;');
    end;

    [Test]
    [HandlerFunctions('H_D9')]
    procedure D9WriteCZ2()
    begin
        Trace.Reset();
        Mode := 'D9WriteCZ2';
        Opens := 0;
        Report.Run(Report::"LT RQM D9");
        AssertTrace('set CZ2 ok;CZ=wCZ2;CZ2=wCZ2;COwn=own;COwn2=own;close z=wCZ2 own=own;run z=wCZ2;');
    end;

    [Test]
    [HandlerFunctions('H_D9')]
    procedure D9WriteCOwn()
    begin
        Trace.Reset();
        Mode := 'D9WriteCOwn';
        Opens := 0;
        Report.Run(Report::"LT RQM D9");
        AssertTrace('set COwn ok;CZ=z0;CZ2=z0;COwn=wCOwn;COwn2=wCOwn;close z=z0 own=wCOwn;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D9')]
    procedure D9WriteCOwn2()
    begin
        Trace.Reset();
        Mode := 'D9WriteCOwn2';
        Opens := 0;
        Report.Run(Report::"LT RQM D9");
        AssertTrace('set COwn2 ok;CZ=z0;CZ2=z0;COwn=wCOwn2;COwn2=wCOwn2;close z=z0 own=wCOwn2;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D9')]
    procedure D9WriteAll()
    begin
        Trace.Reset();
        Mode := 'D9WriteAll';
        Opens := 0;
        Report.Run(Report::"LT RQM D9");
        AssertTrace('set CZ ok;CZ=wCZ;CZ2=wCZ;COwn=own;COwn2=own;set CZ2 ok;CZ=wCZ2;CZ2=wCZ2;COwn=own;COwn2=own;set COwn ok;CZ=wCZ2;CZ2=wCZ2;COwn=wCOwn;COwn2=wCOwn;set COwn2 ok;CZ=wCZ2;CZ2=wCZ2;COwn=wCOwn2;COwn2=wCOwn2;close z=wCZ2 own=wCOwn2;run z=wCZ2;');
    end;

    [Test]
    [HandlerFunctions('H_D10')]
    procedure D10Read()
    begin
        Trace.Reset();
        Mode := 'D10Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D10");
        AssertTrace('CX1=z0;CX1b=z0;close z=z0 own=own;x1close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D10')]
    procedure D10WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D10WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D10");
        AssertTrace('set CX1 ok;CX1=wCX1;CX1b=wCX1;close z=wCX1 own=own;x1close z=wCX1;run z=wCX1;');
    end;

    [Test]
    [HandlerFunctions('H_D10')]
    procedure D10WriteCX1b()
    begin
        Trace.Reset();
        Mode := 'D10WriteCX1b';
        Opens := 0;
        Report.Run(Report::"LT RQM D10");
        AssertTrace('set CX1b ok;CX1=wCX1b;CX1b=wCX1b;close z=wCX1b own=own;x1close z=wCX1b;run z=wCX1b;');
    end;

    [Test]
    [HandlerFunctions('H_D10')]
    procedure D10WriteAll()
    begin
        Trace.Reset();
        Mode := 'D10WriteAll';
        Opens := 0;
        Report.Run(Report::"LT RQM D10");
        AssertTrace('set CX1 ok;CX1=wCX1;CX1b=wCX1;set CX1b ok;CX1=wCX1b;CX1b=wCX1b;close z=wCX1b own=own;x1close z=wCX1b;run z=wCX1b;');
    end;

    [Test]
    [HandlerFunctions('H_D11')]
    procedure D11Read()
    begin
        Trace.Reset();
        Mode := 'D11Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D11");
        AssertTrace('CZ=z0;CX1=z0;close z=z0 own=own;x1close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D11')]
    procedure D11WriteCZ()
    begin
        Trace.Reset();
        Mode := 'D11WriteCZ';
        Opens := 0;
        Report.Run(Report::"LT RQM D11");
        AssertTrace('set CZ ok;CZ=wCZ;CX1=wCZ;close z=wCZ own=own;x1close z=wCZ;run z=wCZ;');
    end;

    [Test]
    [HandlerFunctions('H_D11')]
    procedure D11WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D11WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D11");
        AssertTrace('set CX1 ok;CZ=z0;CX1=z0;close z=z0 own=own;x1close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D11')]
    procedure D11WriteAll()
    begin
        Trace.Reset();
        Mode := 'D11WriteAll';
        Opens := 0;
        Report.Run(Report::"LT RQM D11");
        AssertTrace('set CZ ok;CZ=wCZ;CX1=wCZ;set CX1 ok;CZ=wCZ;CX1=wCZ;close z=wCZ own=own;x1close z=wCZ;run z=wCZ;');
    end;

    [Test]
    [HandlerFunctions('H_D12')]
    procedure D12Read()
    begin
        Trace.Reset();
        Mode := 'D12Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D12");
        AssertTrace('CX2=z0;CX1=z0;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D12')]
    procedure D12WriteCX2()
    begin
        Trace.Reset();
        Mode := 'D12WriteCX2';
        Opens := 0;
        Report.Run(Report::"LT RQM D12");
        AssertTrace('set CX2 ok;CX2=z0;CX1=z0;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D12')]
    procedure D12WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D12WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D12");
        AssertTrace('set CX1 ok;CX2=wCX1;CX1=wCX1;close z=wCX1 own=own;x1close z=wCX1;x2close z=wCX1;run z=wCX1;');
    end;

    [Test]
    [HandlerFunctions('H_D13')]
    procedure D13Read()
    begin
        Trace.Reset();
        Mode := 'D13Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D13");
        AssertTrace('CZ=z0;CX1=z0;close z=z0 own=own;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D13')]
    procedure D13WriteCZ()
    begin
        Trace.Reset();
        Mode := 'D13WriteCZ';
        Opens := 0;
        Report.Run(Report::"LT RQM D13");
        AssertTrace('set CZ ok;CZ=wCZ;CX1=wCZ;close z=wCZ own=own;run z=wCZ;');
    end;

    [Test]
    [HandlerFunctions('H_D13')]
    procedure D13WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D13WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D13");
        AssertTrace('set CX1 ok;CZ=z0;CX1=z0;close z=z0 own=own;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D14')]
    procedure D14Read()
    begin
        Trace.Reset();
        Mode := 'D14Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D14");
        AssertTrace('CX1=z0;CX2=z0;close z=z0 own=own;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D14')]
    procedure D14WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D14WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D14");
        AssertTrace('set CX1 ok;CX1=wCX1;CX2=wCX1;close z=wCX1 own=own;run z=wCX1;');
    end;

    [Test]
    [HandlerFunctions('H_D14')]
    procedure D14WriteCX2()
    begin
        Trace.Reset();
        Mode := 'D14WriteCX2';
        Opens := 0;
        Report.Run(Report::"LT RQM D14");
        AssertTrace('set CX2 ok;CX1=z0;CX2=z0;close z=z0 own=own;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D15')]
    procedure D15Read()
    begin
        Trace.Reset();
        Mode := 'D15Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D15");
        AssertTrace('CZ=z0;CX1=z0;close z=z0 own=own;x1close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D15')]
    procedure D15WriteCZ()
    begin
        Trace.Reset();
        Mode := 'D15WriteCZ';
        Opens := 0;
        Report.Run(Report::"LT RQM D15");
        AssertTrace('set CZ ok;CZ=wCZ;CX1=wCZ;close z=wCZ own=own;x1close z=wCZ;run z=wCZ;');
    end;

    [Test]
    [HandlerFunctions('H_D15')]
    procedure D15WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D15WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D15");
        AssertTrace('set CX1 ok;CZ=z0;CX1=z0;close z=z0 own=own;x1close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D16')]
    procedure D16Read()
    begin
        Trace.Reset();
        Mode := 'D16Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D16");
        AssertTrace('CZ=;CX1=;close z=z0 own=own;x1close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D16')]
    procedure D16WriteCZ()
    begin
        Trace.Reset();
        Mode := 'D16WriteCZ';
        Opens := 0;
        Report.Run(Report::"LT RQM D16");
        AssertTrace('set CZ ok;CZ=wCZ;CX1=wCZ;close z=wCZ own=own;x1close z=wCZ;run z=wCZ;');
    end;

    [Test]
    [HandlerFunctions('H_D16')]
    procedure D16WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D16WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D16");
        AssertTrace('set CX1 ok;CZ=wCX1;CX1=wCX1;close z=wCX1 own=own;x1close z=wCX1;run z=wCX1;');
    end;

    [Test]
    [HandlerFunctions('H_D16')]
    procedure D16WriteCZThenOwn()
    begin
        Trace.Reset();
        Mode := 'D16WriteCZThenOwn';
        Opens := 0;
        Report.Run(Report::"LT RQM D16");
        AssertTrace('set CZ ok;COwn=own;CZ=wCZ;CX1=wCZ;close z=wCZ own=own;x1close z=wCZ;run z=wCZ;');
    end;

    [Test]
    [HandlerFunctions('H_D16')]
    procedure D16WriteCX1ThenOwn()
    begin
        Trace.Reset();
        Mode := 'D16WriteCX1ThenOwn';
        Opens := 0;
        Report.Run(Report::"LT RQM D16");
        AssertTrace('set CX1 ok;COwn=own;CZ=wCX1;CX1=wCX1;close z=wCX1 own=own;x1close z=wCX1;run z=wCX1;');
    end;

    [Test]
    [HandlerFunctions('H_D17')]
    procedure D17Read()
    begin
        Trace.Reset();
        Mode := 'D17Read';
        Opens := 0;
        Report.Run(Report::"LT RQM D17");
        AssertTrace('CX1=;CX2=;close z=z0 own=own;x1close z=z0;x2close z=z0;run z=z0;');
    end;

    [Test]
    [HandlerFunctions('H_D17')]
    procedure D17WriteCX1()
    begin
        Trace.Reset();
        Mode := 'D17WriteCX1';
        Opens := 0;
        Report.Run(Report::"LT RQM D17");
        AssertTrace('set CX1 ok;CX1=wCX1;CX2=wCX1;close z=wCX1 own=own;x1close z=wCX1;x2close z=wCX1;run z=wCX1;');
    end;

    [Test]
    [HandlerFunctions('H_D17')]
    procedure D17WriteCX2()
    begin
        Trace.Reset();
        Mode := 'D17WriteCX2';
        Opens := 0;
        Report.Run(Report::"LT RQM D17");
        AssertTrace('set CX2 ok;CX1=wCX2;CX2=wCX2;close z=wCX2 own=own;x1close z=wCX2;x2close z=wCX2;run z=wCX2;');
    end;

    [Test]
    [HandlerFunctions('H_D17')]
    procedure D17WriteCX1ThenOwn()
    begin
        Trace.Reset();
        Mode := 'D17WriteCX1ThenOwn';
        Opens := 0;
        Report.Run(Report::"LT RQM D17");
        AssertTrace('set CX1 ok;COwn=own;CX1=wCX1;CX2=wCX1;close z=wCX1 own=own;x1close z=wCX1;x2close z=wCX1;run z=wCX1;');
    end;

    [Test]
    [HandlerFunctions('H_D17')]
    procedure D17WriteCX2ThenOwn()
    begin
        Trace.Reset();
        Mode := 'D17WriteCX2ThenOwn';
        Opens := 0;
        Report.Run(Report::"LT RQM D17");
        AssertTrace('set CX2 ok;COwn=own;CX1=wCX2;CX2=wCX2;close z=wCX2 own=own;x1close z=wCX2;x2close z=wCX2;run z=wCX2;');
    end;

    [RequestPageHandler]
    procedure H_D1(var Page: TestRequestPage "LT RQM D1")
    begin
        case Mode of
            'D1Read':
                begin
                    if not Try1(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D1WriteCX1':
                begin
                    if not Try2(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try1(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D2(var Page: TestRequestPage "LT RQM D2")
    begin
        case Mode of
            'D2Read':
                begin
                    if not Try3(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D2WriteCX1':
                begin
                    if not Try4(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D3(var Page: TestRequestPage "LT RQM D3")
    begin
        case Mode of
            'D3Read':
                begin
                    if not Try5(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D3WriteCZ':
                begin
                    if not Try7(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D3WriteCX1':
                begin
                    if not Try8(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D3WriteAll':
                begin
                    if not Try7(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try8(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D4(var Page: TestRequestPage "LT RQM D4")
    begin
        case Mode of
            'D4Read':
                begin
                    if not Try9(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try10(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D4WriteCZ':
                begin
                    if not Try11(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try9(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try10(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D4WriteCX1':
                begin
                    if not Try12(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try9(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try10(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D5(var Page: TestRequestPage "LT RQM D5")
    begin
        case Mode of
            'D5Read':
                begin
                    if not Try13(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try14(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D5WriteCX1':
                begin
                    if not Try15(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try13(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try14(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D5WriteCX2':
                begin
                    if not Try16(Page) then
                        Trace.Add('set CX2 ERR ' + GetLastErrorText());
                    if not Try13(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try14(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D5WriteAll':
                begin
                    if not Try15(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try13(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try14(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    if not Try16(Page) then
                        Trace.Add('set CX2 ERR ' + GetLastErrorText());
                    if not Try13(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try14(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D6(var Page: TestRequestPage "LT RQM D6")
    begin
        case Mode of
            'D6Read':
                begin
                    if not Try17(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try18(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D6WriteCX1':
                begin
                    if not Try19(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try17(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try18(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D6WriteCX2':
                begin
                    if not Try20(Page) then
                        Trace.Add('set CX2 ERR ' + GetLastErrorText());
                    if not Try17(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try18(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D7(var Page: TestRequestPage "LT RQM D7")
    begin
        case Mode of
            'D7Read':
                begin
                    if not Try21(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try23(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D7WriteCZ':
                begin
                    if not Try24(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try21(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try23(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D7WriteCX1':
                begin
                    if not Try25(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try21(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try23(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D7WriteCX2':
                begin
                    if not Try26(Page) then
                        Trace.Add('set CX2 ERR ' + GetLastErrorText());
                    if not Try21(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try23(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D7WriteAll':
                begin
                    if not Try24(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try21(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try23(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    if not Try25(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try21(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try23(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    if not Try26(Page) then
                        Trace.Add('set CX2 ERR ' + GetLastErrorText());
                    if not Try21(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try22(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try23(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D8(var Page: TestRequestPage "LT RQM D8")
    begin
        case Mode of
            'D8Read':
                begin
                    if not Try27(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D8WriteCZ':
                begin
                    if not Try30(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try27(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D8WriteCX1':
                begin
                    if not Try31(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try27(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D8WriteCX2':
                begin
                    if not Try32(Page) then
                        Trace.Add('set CX2 ERR ' + GetLastErrorText());
                    if not Try27(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D9(var Page: TestRequestPage "LT RQM D9")
    begin
        case Mode of
            'D9Read':
                begin
                    if not Try33(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CZ2 ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('COwn2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D9WriteCZ':
                begin
                    if not Try37(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CZ2 ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('COwn2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D9WriteCZ2':
                begin
                    if not Try38(Page) then
                        Trace.Add('set CZ2 ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CZ2 ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('COwn2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D9WriteCOwn':
                begin
                    if not Try39(Page) then
                        Trace.Add('set COwn ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CZ2 ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('COwn2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D9WriteCOwn2':
                begin
                    if not Try40(Page) then
                        Trace.Add('set COwn2 ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CZ2 ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('COwn2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D9WriteAll':
                begin
                    if not Try37(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CZ2 ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('COwn2 ERR ' + GetLastErrorText());
                    if not Try38(Page) then
                        Trace.Add('set CZ2 ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CZ2 ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('COwn2 ERR ' + GetLastErrorText());
                    if not Try39(Page) then
                        Trace.Add('set COwn ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CZ2 ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('COwn2 ERR ' + GetLastErrorText());
                    if not Try40(Page) then
                        Trace.Add('set COwn2 ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CZ2 ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('COwn2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D10(var Page: TestRequestPage "LT RQM D10")
    begin
        case Mode of
            'D10Read':
                begin
                    if not Try41(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try42(Page) then
                        Trace.Add('CX1b ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D10WriteCX1':
                begin
                    if not Try43(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try41(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try42(Page) then
                        Trace.Add('CX1b ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D10WriteCX1b':
                begin
                    if not Try44(Page) then
                        Trace.Add('set CX1b ERR ' + GetLastErrorText());
                    if not Try41(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try42(Page) then
                        Trace.Add('CX1b ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D10WriteAll':
                begin
                    if not Try43(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try41(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try42(Page) then
                        Trace.Add('CX1b ERR ' + GetLastErrorText());
                    if not Try44(Page) then
                        Trace.Add('set CX1b ERR ' + GetLastErrorText());
                    if not Try41(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try42(Page) then
                        Trace.Add('CX1b ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D11(var Page: TestRequestPage "LT RQM D11")
    begin
        case Mode of
            'D11Read':
                begin
                    if not Try45(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try46(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D11WriteCZ':
                begin
                    if not Try47(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try45(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try46(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D11WriteCX1':
                begin
                    if not Try48(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try45(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try46(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D11WriteAll':
                begin
                    if not Try47(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try45(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try46(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try48(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try45(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try46(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D12(var Page: TestRequestPage "LT RQM D12")
    begin
        case Mode of
            'D12Read':
                begin
                    if not Try49(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    if not Try50(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D12WriteCX2':
                begin
                    if not Try51(Page) then
                        Trace.Add('set CX2 ERR ' + GetLastErrorText());
                    if not Try49(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    if not Try50(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D12WriteCX1':
                begin
                    if not Try52(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try49(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    if not Try50(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D13(var Page: TestRequestPage "LT RQM D13")
    begin
        case Mode of
            'D13Read':
                begin
                    if not Try53(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try54(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D13WriteCZ':
                begin
                    if not Try55(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try53(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try54(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D13WriteCX1':
                begin
                    if not Try56(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try53(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try54(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D14(var Page: TestRequestPage "LT RQM D14")
    begin
        case Mode of
            'D14Read':
                begin
                    if not Try57(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try58(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D14WriteCX1':
                begin
                    if not Try59(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try57(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try58(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D14WriteCX2':
                begin
                    if not Try60(Page) then
                        Trace.Add('set CX2 ERR ' + GetLastErrorText());
                    if not Try57(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try58(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D15(var Page: TestRequestPage "LT RQM D15")
    begin
        case Mode of
            'D15Read':
                begin
                    if not Try61(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try62(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D15WriteCZ':
                begin
                    if not Try63(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try61(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try62(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D15WriteCX1':
                begin
                    if not Try64(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try61(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try62(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D16(var Page: TestRequestPage "LT RQM D16")
    begin
        case Mode of
            'D16Read':
                begin
                    if not Try65(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try66(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D16WriteCZ':
                begin
                    if not Try67(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try65(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try66(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D16WriteCX1':
                begin
                    if not Try68(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try65(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try66(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D16WriteCZThenOwn':
                begin
                    if not Try67(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try69(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try65(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try66(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D16WriteCX1ThenOwn':
                begin
                    if not Try68(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try69(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try65(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try66(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_D17(var Page: TestRequestPage "LT RQM D17")
    begin
        case Mode of
            'D17Read':
                begin
                    if not Try70(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try71(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D17WriteCX1':
                begin
                    if not Try72(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try70(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try71(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D17WriteCX2':
                begin
                    if not Try73(Page) then
                        Trace.Add('set CX2 ERR ' + GetLastErrorText());
                    if not Try70(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try71(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D17WriteCX1ThenOwn':
                begin
                    if not Try72(Page) then
                        Trace.Add('set CX1 ERR ' + GetLastErrorText());
                    if not Try74(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try70(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try71(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'D17WriteCX2ThenOwn':
                begin
                    if not Try73(Page) then
                        Trace.Add('set CX2 ERR ' + GetLastErrorText());
                    if not Try74(Page) then
                        Trace.Add('COwn ERR ' + GetLastErrorText());
                    if not Try70(Page) then
                        Trace.Add('CX1 ERR ' + GetLastErrorText());
                    if not Try71(Page) then
                        Trace.Add('CX2 ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [TryFunction]
    local procedure Try1(var Page: TestRequestPage "LT RQM D1")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try2(var Page: TestRequestPage "LT RQM D1")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try3(var Page: TestRequestPage "LT RQM D2")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try4(var Page: TestRequestPage "LT RQM D2")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try5(var Page: TestRequestPage "LT RQM D3")
    begin
        Trace.Add('CZ=' + Format(Page.CZ.Value()));
    end;

    [TryFunction]
    local procedure Try6(var Page: TestRequestPage "LT RQM D3")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try7(var Page: TestRequestPage "LT RQM D3")
    begin
        Page.CZ.SetValue('wCZ');
        Trace.Add('set CZ ok');
    end;

    [TryFunction]
    local procedure Try8(var Page: TestRequestPage "LT RQM D3")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try9(var Page: TestRequestPage "LT RQM D4")
    begin
        Trace.Add('CZ=' + Format(Page.CZ.Value()));
    end;

    [TryFunction]
    local procedure Try10(var Page: TestRequestPage "LT RQM D4")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try11(var Page: TestRequestPage "LT RQM D4")
    begin
        Page.CZ.SetValue('wCZ');
        Trace.Add('set CZ ok');
    end;

    [TryFunction]
    local procedure Try12(var Page: TestRequestPage "LT RQM D4")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try13(var Page: TestRequestPage "LT RQM D5")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try14(var Page: TestRequestPage "LT RQM D5")
    begin
        Trace.Add('CX2=' + Format(Page.CX2.Value()));
    end;

    [TryFunction]
    local procedure Try15(var Page: TestRequestPage "LT RQM D5")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try16(var Page: TestRequestPage "LT RQM D5")
    begin
        Page.CX2.SetValue('wCX2');
        Trace.Add('set CX2 ok');
    end;

    [TryFunction]
    local procedure Try17(var Page: TestRequestPage "LT RQM D6")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try18(var Page: TestRequestPage "LT RQM D6")
    begin
        Trace.Add('CX2=' + Format(Page.CX2.Value()));
    end;

    [TryFunction]
    local procedure Try19(var Page: TestRequestPage "LT RQM D6")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try20(var Page: TestRequestPage "LT RQM D6")
    begin
        Page.CX2.SetValue('wCX2');
        Trace.Add('set CX2 ok');
    end;

    [TryFunction]
    local procedure Try21(var Page: TestRequestPage "LT RQM D7")
    begin
        Trace.Add('CZ=' + Format(Page.CZ.Value()));
    end;

    [TryFunction]
    local procedure Try22(var Page: TestRequestPage "LT RQM D7")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try23(var Page: TestRequestPage "LT RQM D7")
    begin
        Trace.Add('CX2=' + Format(Page.CX2.Value()));
    end;

    [TryFunction]
    local procedure Try24(var Page: TestRequestPage "LT RQM D7")
    begin
        Page.CZ.SetValue('wCZ');
        Trace.Add('set CZ ok');
    end;

    [TryFunction]
    local procedure Try25(var Page: TestRequestPage "LT RQM D7")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try26(var Page: TestRequestPage "LT RQM D7")
    begin
        Page.CX2.SetValue('wCX2');
        Trace.Add('set CX2 ok');
    end;

    [TryFunction]
    local procedure Try27(var Page: TestRequestPage "LT RQM D8")
    begin
        Trace.Add('CZ=' + Format(Page.CZ.Value()));
    end;

    [TryFunction]
    local procedure Try28(var Page: TestRequestPage "LT RQM D8")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try29(var Page: TestRequestPage "LT RQM D8")
    begin
        Trace.Add('CX2=' + Format(Page.CX2.Value()));
    end;

    [TryFunction]
    local procedure Try30(var Page: TestRequestPage "LT RQM D8")
    begin
        Page.CZ.SetValue('wCZ');
        Trace.Add('set CZ ok');
    end;

    [TryFunction]
    local procedure Try31(var Page: TestRequestPage "LT RQM D8")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try32(var Page: TestRequestPage "LT RQM D8")
    begin
        Page.CX2.SetValue('wCX2');
        Trace.Add('set CX2 ok');
    end;

    [TryFunction]
    local procedure Try33(var Page: TestRequestPage "LT RQM D9")
    begin
        Trace.Add('CZ=' + Format(Page.CZ.Value()));
    end;

    [TryFunction]
    local procedure Try34(var Page: TestRequestPage "LT RQM D9")
    begin
        Trace.Add('CZ2=' + Format(Page.CZ2.Value()));
    end;

    [TryFunction]
    local procedure Try35(var Page: TestRequestPage "LT RQM D9")
    begin
        Trace.Add('COwn=' + Format(Page.COwn.Value()));
    end;

    [TryFunction]
    local procedure Try36(var Page: TestRequestPage "LT RQM D9")
    begin
        Trace.Add('COwn2=' + Format(Page.COwn2.Value()));
    end;

    [TryFunction]
    local procedure Try37(var Page: TestRequestPage "LT RQM D9")
    begin
        Page.CZ.SetValue('wCZ');
        Trace.Add('set CZ ok');
    end;

    [TryFunction]
    local procedure Try38(var Page: TestRequestPage "LT RQM D9")
    begin
        Page.CZ2.SetValue('wCZ2');
        Trace.Add('set CZ2 ok');
    end;

    [TryFunction]
    local procedure Try39(var Page: TestRequestPage "LT RQM D9")
    begin
        Page.COwn.SetValue('wCOwn');
        Trace.Add('set COwn ok');
    end;

    [TryFunction]
    local procedure Try40(var Page: TestRequestPage "LT RQM D9")
    begin
        Page.COwn2.SetValue('wCOwn2');
        Trace.Add('set COwn2 ok');
    end;

    [TryFunction]
    local procedure Try41(var Page: TestRequestPage "LT RQM D10")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try42(var Page: TestRequestPage "LT RQM D10")
    begin
        Trace.Add('CX1b=' + Format(Page.CX1b.Value()));
    end;

    [TryFunction]
    local procedure Try43(var Page: TestRequestPage "LT RQM D10")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try44(var Page: TestRequestPage "LT RQM D10")
    begin
        Page.CX1b.SetValue('wCX1b');
        Trace.Add('set CX1b ok');
    end;

    [TryFunction]
    local procedure Try45(var Page: TestRequestPage "LT RQM D11")
    begin
        Trace.Add('CZ=' + Format(Page.CZ.Value()));
    end;

    [TryFunction]
    local procedure Try46(var Page: TestRequestPage "LT RQM D11")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try47(var Page: TestRequestPage "LT RQM D11")
    begin
        Page.CZ.SetValue('wCZ');
        Trace.Add('set CZ ok');
    end;

    [TryFunction]
    local procedure Try48(var Page: TestRequestPage "LT RQM D11")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try49(var Page: TestRequestPage "LT RQM D12")
    begin
        Trace.Add('CX2=' + Format(Page.CX2.Value()));
    end;

    [TryFunction]
    local procedure Try50(var Page: TestRequestPage "LT RQM D12")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try51(var Page: TestRequestPage "LT RQM D12")
    begin
        Page.CX2.SetValue('wCX2');
        Trace.Add('set CX2 ok');
    end;

    [TryFunction]
    local procedure Try52(var Page: TestRequestPage "LT RQM D12")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try53(var Page: TestRequestPage "LT RQM D13")
    begin
        Trace.Add('CZ=' + Format(Page.CZ.Value()));
    end;

    [TryFunction]
    local procedure Try54(var Page: TestRequestPage "LT RQM D13")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try55(var Page: TestRequestPage "LT RQM D13")
    begin
        Page.CZ.SetValue('wCZ');
        Trace.Add('set CZ ok');
    end;

    [TryFunction]
    local procedure Try56(var Page: TestRequestPage "LT RQM D13")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try57(var Page: TestRequestPage "LT RQM D14")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try58(var Page: TestRequestPage "LT RQM D14")
    begin
        Trace.Add('CX2=' + Format(Page.CX2.Value()));
    end;

    [TryFunction]
    local procedure Try59(var Page: TestRequestPage "LT RQM D14")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try60(var Page: TestRequestPage "LT RQM D14")
    begin
        Page.CX2.SetValue('wCX2');
        Trace.Add('set CX2 ok');
    end;

    [TryFunction]
    local procedure Try61(var Page: TestRequestPage "LT RQM D15")
    begin
        Trace.Add('CZ=' + Format(Page.CZ.Value()));
    end;

    [TryFunction]
    local procedure Try62(var Page: TestRequestPage "LT RQM D15")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try63(var Page: TestRequestPage "LT RQM D15")
    begin
        Page.CZ.SetValue('wCZ');
        Trace.Add('set CZ ok');
    end;

    [TryFunction]
    local procedure Try64(var Page: TestRequestPage "LT RQM D15")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try65(var Page: TestRequestPage "LT RQM D16")
    begin
        Trace.Add('CZ=' + Format(Page.CZ.Value()));
    end;

    [TryFunction]
    local procedure Try66(var Page: TestRequestPage "LT RQM D16")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try67(var Page: TestRequestPage "LT RQM D16")
    begin
        Page.CZ.SetValue('wCZ');
        Trace.Add('set CZ ok');
    end;

    [TryFunction]
    local procedure Try68(var Page: TestRequestPage "LT RQM D16")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try69(var Page: TestRequestPage "LT RQM D16")
    begin
        Trace.Add('COwn=' + Format(Page.COwn.Value()));
    end;

    [TryFunction]
    local procedure Try70(var Page: TestRequestPage "LT RQM D17")
    begin
        Trace.Add('CX1=' + Format(Page.CX1.Value()));
    end;

    [TryFunction]
    local procedure Try71(var Page: TestRequestPage "LT RQM D17")
    begin
        Trace.Add('CX2=' + Format(Page.CX2.Value()));
    end;

    [TryFunction]
    local procedure Try72(var Page: TestRequestPage "LT RQM D17")
    begin
        Page.CX1.SetValue('wCX1');
        Trace.Add('set CX1 ok');
    end;

    [TryFunction]
    local procedure Try73(var Page: TestRequestPage "LT RQM D17")
    begin
        Page.CX2.SetValue('wCX2');
        Trace.Add('set CX2 ok');
    end;

    [TryFunction]
    local procedure Try74(var Page: TestRequestPage "LT RQM D17")
    begin
        Trace.Add('COwn=' + Format(Page.COwn.Value()));
    end;

    local procedure AssertTrace(Expected: Text)
    var
        Actual: Text;
    begin
        Actual := Trace.Joined();
        if Actual <> Expected then
            Error('expected <%1>, got <%2>', Expected, Actual);
    end;
}
