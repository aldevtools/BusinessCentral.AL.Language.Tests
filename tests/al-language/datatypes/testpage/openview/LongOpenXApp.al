// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage.
// local object: a list page of app A extended by one page extension in app B and one in app D, each with a function column and OnAfterGetRecord (ids 86534-86541; objects in the cross-app fixtures A, B and D)
// Fixtures used: Probe Observer (codeunit 69160); AL Language XApp A, B and D
// Probe (al-runtime-rs issue 6924 / PR 10984 review round 1): Last() after OpenView at 21 and 41 rows. Log: R OnAfterGetRecord, C OnAfterGetCurrRecord, EB/ED extension row trigger, XB/XD function column.
// Result (27.5, 28.5 and 29.0, identical): row trigger R, then the extension of app B (EB), then the extension of app D (ED); column functions in column order = reverse (XD, XB). The corpus runs one install order (the CI app set); the other order is not measured here. B comes before D by app id and by app name and after D by publisher (Mike before Zulu), so the result excludes publisher order.
// CLAIM: In the CI app set the page extension of app B runs before the one of app D (not publisher order); the column functions run in the reverse order. One install order only.
// BC versions: 27, 28, 29

codeunit 86541 "LOF XApp Tests"
{
    Subtype = Test;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LOF XA Log";

    local procedure Initialize(Count: Integer)
    var
        Row: Record "LOF XA Row";
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        Log.Take();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
    end;

    [Test]
    procedure ExtTwoApps_OpenView_21Rows_Last()
    var
        P: TestPage "LOF XA List";
    begin
        Initialize(21);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColB', P.ColB.Value());
        Observer.Observe('colColD', P.ColD.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '111:R1;EB1;ED1;XD1;XB1;R2;EB2;ED2;XD2;XB2;R3;EB3;ED3;XD3;XB3;R4;EB4;ED4;XD4;XB4;R5;EB5;ED5;XD5;XB5;R6;EB6;ED6;XD6;XB6;R7;EB7;ED7;XD7;XB7;R8;EB8;ED8;XD8;XB8;R9;EB9;ED9;XD9;XB9;R10;EB10;ED10;XD10;XB10;R11;EB11;ED11;XD11;XB11;R12;EB12;ED12;XD12;XB12;R13;EB13;ED13;XD13;XB13;R14;EB14;ED14;XD14;XB14;R15;EB15;ED15;XD15;XB15;R16;EB16;ED16;XD16;XB16;R17;EB17;ED17;XD17;XB17;R18;EB18;ED18;XD18;XB18;R19;EB19;ED19;XD19;XB19;R20;EB20;ED20;XD20;XB20;R1;EB1;ED1;R1;EB1;ED1;XD1;XB1;C1;XD1;XB1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '21');
        Observer.Expect('lastLog', '16:R20;EB20;ED20;R21;EB21;ED21;XD21;XB21;R21;EB21;ED21;XD21;XB21;C21;XD21;XB21');
        Observer.Expect('colColB', 'xB21');
        Observer.Expect('colColD', 'xD21');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '20');
        Observer.Expect('prevLog', '11:R20;EB20;ED20;R20;EB20;ED20;XD20;XB20;C20;XD20;XB20');
        Observer.Verify();
    end;

    [Test]
    procedure ExtTwoApps_OpenView_41Rows_Last()
    var
        P: TestPage "LOF XA List";
    begin
        Initialize(41);
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('lastShown', P.Id.Value());
        Observer.Observe('lastLog', Log.Take());
        Observer.Observe('colColB', P.ColB.Value());
        Observer.Observe('colColD', P.ColD.Value());
        Observer.Observe('prev', Format(P.Previous()));
        Observer.Observe('prevShown', P.Id.Value());
        Observer.Observe('prevLog', Log.Take());
        P.Close();
        Observer.Expect('open', '111:R1;EB1;ED1;XD1;XB1;R2;EB2;ED2;XD2;XB2;R3;EB3;ED3;XD3;XB3;R4;EB4;ED4;XD4;XB4;R5;EB5;ED5;XD5;XB5;R6;EB6;ED6;XD6;XB6;R7;EB7;ED7;XD7;XB7;R8;EB8;ED8;XD8;XB8;R9;EB9;ED9;XD9;XB9;R10;EB10;ED10;XD10;XB10;R11;EB11;ED11;XD11;XB11;R12;EB12;ED12;XD12;XB12;R13;EB13;ED13;XD13;XB13;R14;EB14;ED14;XD14;XB14;R15;EB15;ED15;XD15;XB15;R16;EB16;ED16;XD16;XB16;R17;EB17;ED17;XD17;XB17;R18;EB18;ED18;XD18;XB18;R19;EB19;ED19;XD19;XB19;R20;EB20;ED20;XD20;XB20;R1;EB1;ED1;R1;EB1;ED1;XD1;XB1;C1;XD1;XB1');
        Observer.Expect('last', 'Yes');
        Observer.Expect('lastShown', '41');
        Observer.Expect('lastLog', '116:R20;EB20;ED20;R21;EB21;ED21;XD21;XB21;R22;EB22;ED22;XD22;XB22;R23;EB23;ED23;XD23;XB23;R24;EB24;ED24;XD24;XB24;R25;EB25;ED25;XD25;XB25;R26;EB26;ED26;XD26;XB26;R27;EB27;ED27;XD27;XB27;R28;EB28;ED28;XD28;XB28;R29;EB29;ED29;XD29;XB29;R30;EB30;ED30;XD30;XB30;R31;EB31;ED31;XD31;XB31;R32;EB32;ED32;XD32;XB32;R33;EB33;ED33;XD33;XB33;R34;EB34;ED34;XD34;XB34;R35;EB35;ED35;XD35;XB35;R36;EB36;ED36;XD36;XB36;R37;EB37;ED37;XD37;XB37;R38;EB38;ED38;XD38;XB38;R39;EB39;ED39;XD39;XB39;R40;EB40;ED40;XD40;XB40;R41;EB41;ED41;XD41;XB41;R41;EB41;ED41;XD41;XB41;C41;XD41;XB41');
        Observer.Expect('colColB', 'xB41');
        Observer.Expect('colColD', 'xD41');
        Observer.Expect('prev', 'Yes');
        Observer.Expect('prevShown', '40');
        Observer.Expect('prevLog', '11:R40;EB40;ED40;R40;EB40;ED40;XD40;XB40;C40;XD40;XB40');
        Observer.Verify();
    end;
}
