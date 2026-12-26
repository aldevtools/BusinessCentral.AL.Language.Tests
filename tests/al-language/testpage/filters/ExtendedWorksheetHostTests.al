// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ExtendedWorksheetHostFixtures.al
// Probe: when the FactBox of a Worksheet over a temporary table (InsertAllowed = false) runs OnAfterGetCurrRecord at the open, the fill,
//   TestPage.GoToKey and a SetFilter or First that leaves the row (al-runner issue 8230). Hosts differ in their own page triggers, the
//   terms of the SubPageLink, a Provider and the area of the part; PlainMod/Del/Ins and CurrOwnMod/Del/Ins change the FactBox's row first.
//   Log: P, Q and L = the part's OnAfterGetCurrRecord, R and C = the page's OnAfterGetRecord and OnAfterGetCurrRecord, F and N =
//   OnFindRecord and OnNextRecord; the number is the row id.
// Results on BC 28.5 (standalone app).
// BC versions: 27 - 29

namespace AlLanguage.TestPage;

using AlLanguage.XappA;

codeunit 93921 "XA HXT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA HXT Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Plain_Open()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Fill()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:P:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Go1()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Go2()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:P:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Go3()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Go6()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Go3Go5()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:1;P:2;P:3;P:4;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Go3Go1()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Go3Go3()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:1;P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_StayEq()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_StayEqBool()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_StayNormal()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_StayEmpty()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_StayFirst()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_Open()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_Fill()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;P:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_Go1()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_Go2()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:P:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_Go3()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_Go6()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_Go3Go5()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:1;P:2;P:3;P:4;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_Go3Go1()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_Go3Go3()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:1;P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_StayEq()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:R:1;R:2;R:3;R:4;R:5;R:6;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_StayEqBool()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:R:1;R:2;R:3;R:4;R:5;R:6;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_StayNormal()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:R:2;R:5;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_StayEmpty()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:R:1;R:2;R:3;R:4;R:5;R:6;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_StayFirst()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_Open()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:C:0;P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_Fill()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:C:1;P:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_Go1()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_Go2()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:C:2;P:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_Go3()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:C:2;P:2;C:3;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_Go6()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:C:2;P:2;C:3;P:3;C:4;P:4;C:5;P:5;C:6;P:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_Go3Go5()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:C:1;P:1;C:2;P:2;C:3;P:3;C:4;P:4;C:5;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_Go3Go1()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:C:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_Go3Go3()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:C:1;P:1;C:2;P:2;C:3;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_StayEq()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:C:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_StayEqBool()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:C:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_StayNormal()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:C:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_StayEmpty()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:C:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_StayFirst()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Open()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:C:0;P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Fill()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:R:1;R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;P:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Go1()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Go2()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:R:2;R:2;C:2;P:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Go3()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:R:2;R:2;C:2;P:2;R:3;R:3;C:3;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Go6()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:R:2;R:2;C:2;P:2;R:3;R:3;C:3;P:3;R:4;R:4;C:4;P:4;R:5;R:5;C:5;P:5;R:6;R:6;C:6;P:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Go3Go5()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:R:1;R:1;C:1;P:1;R:2;R:2;C:2;P:2;R:3;R:3;C:3;P:3;R:4;R:4;C:4;P:4;R:5;R:5;C:5;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Go3Go1()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:R:1;R:1;C:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Go3Go3()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:R:1;R:1;C:1;P:1;R:2;R:2;C:2;P:2;R:3;R:3;C:3;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_StayEq()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_StayEqBool()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_StayNormal()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:R:2;R:5;R:2;R:2;C:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_StayEmpty()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_StayFirst()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Open()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:F:=><;P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Fill()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:F:=><;P:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Go1()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Go2()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:P:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Go3()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Go6()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Go3Go5()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:1;P:2;P:3;P:4;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Go3Go1()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Go3Go3()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:1;P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_StayEq()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:F:-;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_StayEqBool()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:F:-;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_StayNormal()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:F:-;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_StayEmpty()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:F:-;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_StayFirst()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_Open()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:F:=><;P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_Fill()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:F:=><;N:1;N:1;N:1;N:1;N:1;N:1;N:-1;P:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_Go1()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_Go2()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:P:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_Go3()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_Go6()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_Go3Go5()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:1;P:2;P:3;P:4;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_Go3Go1()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_Go3Go3()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:1;P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_StayEq()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:F:-;N:1;N:1;N:1;N:1;N:1;N:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_StayEqBool()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:F:-;N:1;N:1;N:1;N:1;N:1;N:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_StayNormal()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:F:-;N:1;N:1;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_StayEmpty()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:F:-;N:1;N:1;N:1;N:1;N:1;N:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_StayFirst()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_Open()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure Const_Fill()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:P:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_Go1()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_Go2()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:P:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_Go3()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_Go6()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_Go3Go5()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:1;P:2;P:3;P:4;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_Go3Go1()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_Go3Go3()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:1;P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_StayEq()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_StayEqBool()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_StayNormal()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_StayEmpty()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_StayFirst()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_Open()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_Fill()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:P:1;P:1;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_Go1()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_Go2()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:P:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_Go3()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_Go6()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_Go3Go5()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:1;P:2;P:3;P:4;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_Go3Go1()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:P:1;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_Go3Go3()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:1;P:2;P:3;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_StayEq()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_StayEqBool()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_StayNormal()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_StayEmpty()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_StayFirst()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_Open()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure Term_Fill()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:P:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_Go1()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_Go2()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:P:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_Go3()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_Go6()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_Go3Go5()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:1;P:2;P:3;P:4;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_Go3Go1()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_Go3Go3()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:1;P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_StayEq()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_StayEqBool()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_StayNormal()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_StayEmpty()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_StayFirst()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_Open()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:P:0;Q:0;');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_Fill()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:P:1;Q:1;P:1;Q:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Expect('second', '1,Quote:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_Go1()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Expect('second', '1,Quote:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_Go2()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:P:2;Q:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Expect('second', '2,Order:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_Go3()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;Q:2;P:3;Q:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Expect('second', '3,Return Order:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_Go6()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:P:2;Q:2;P:3;Q:3;P:4;Q:4;P:5;Q:5;P:6;Q:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Expect('second', '6,Return Order:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_Go3Go5()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:1;Q:1;P:2;Q:2;P:3;Q:3;P:4;Q:4;P:5;Q:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Expect('second', '5,Order:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_Go3Go1()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:P:1;Q:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Expect('second', '1,Quote:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_Go3Go3()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:1;Q:1;P:2;Q:2;P:3;Q:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Expect('second', '3,Return Order:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_StayEq()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;Q:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Expect('second', '1,Quote:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_StayEqBool()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;Q:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Expect('second', '1,Quote:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_StayNormal()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', '2,Order,111:');
        Observer.Expect('second', '2,Order:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_StayEmpty()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;Q:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Expect('second', '1,Quote:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_StayFirst()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Expect('second', '1,Quote:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_Open()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:L:0;L:0;L:0;');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_Fill()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:L:1;L:1;');
        Observer.Expect('part', '1,Quote,0:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_Go1()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,0:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_Go2()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:L:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_Go3()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:L:2;L:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_Go6()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:L:2;L:3;L:4;L:5;L:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_Go3Go5()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:L:1;L:2;L:3;L:4;L:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_Go3Go1()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:L:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_Go3Go3()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:L:1;L:2;L:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_StayEq()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:L:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_StayEqBool()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:L:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_StayNormal()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_StayEmpty()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:L:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_StayFirst()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,0:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_Open()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:L:0;L:0;');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_Fill()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:L:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_Go1()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_Go2()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:L:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_Go3()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:L:2;L:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_Go6()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:L:2;L:3;L:4;L:5;L:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_Go3Go5()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:L:1;L:2;L:3;L:4;L:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_Go3Go1()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:L:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_Go3Go3()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:L:1;L:2;L:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_StayEq()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:L:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_StayEqBool()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:L:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_StayNormal()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_StayEmpty()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:L:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_StayFirst()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_Open()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:P:0;P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_Fill()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_Go1()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_Go2()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:P:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_Go3()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_Go6()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_Go3Go5()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:1;P:2;P:3;P:4;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_Go3Go1()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_Go3Go3()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:1;P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_StayEq()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_StayEqBool()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_StayNormal()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_StayEmpty()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_StayFirst()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Open()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Observer.Observe('open', '-' + ':' + Log.Take());
        P.Close();
        Observer.Expect('open', '-:P:0;');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Fill()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('fill', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('fill', '1:P:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Go1()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Go2()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '2:P:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Go3()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Go6()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(6);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '6:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '6,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Go3Go5()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:1;P:2;P:3;P:4;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Go3Go1()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(1);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Go3Go3()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:1;P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_StayEq()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_StayEqBool()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_StayNormal()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Order&');
        Observer.Expect('stay', '2:P:2;');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_StayEmpty()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_StayFirst()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainMod_Read()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(2);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainMod_Eq()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(2);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainMod_EqBool()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(2);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainMod_Normal()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(2);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainMod_Empty()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(2);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainMod_First()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDel_Read()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(2);
        Line.Delete();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDel_Eq()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(2);
        Line.Delete();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDel_EqBool()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(2);
        Line.Delete();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDel_Normal()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(2);
        Line.Delete();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', '2,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDel_Empty()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(2);
        Line.Delete();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDel_First()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.Delete();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainIns_Read()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(2);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 2;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:P:1;P:2;');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainIns_Eq()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(2);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 2;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:P:1;P:2;');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainIns_EqBool()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(2);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 2;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:P:1;P:2;');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainIns_Normal()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(2);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 2;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:P:1;P:2;');
        Observer.Expect('stay', '2:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainIns_Empty()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(2);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        P.Filter.SetFilter(DocType, 'Order');
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 2;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:P:1;P:2;');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainIns_First()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(1);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 1;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnMod_Eq()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(2);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:C:1;P:1;P:1;C:2;P:2;');
        Observer.Expect('stay', '1:C:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnMod_First()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:C:1;P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnDel_Eq()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(2);
        Line.Delete();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:C:1;P:1;P:1;C:2;P:2;');
        Observer.Expect('stay', '1:C:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnDel_First()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.Delete();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:C:1;P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnIns_Eq()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(2);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 2;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:C:1;P:1;C:2;P:2;');
        Observer.Expect('stay', '1:C:1;P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnIns_First()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(1);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 1;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:C:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFilter_Eq()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter("Doc Filter", '=Order');
        Observer.Observe('get', P.Filter.GetFilter("Doc Filter"));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('get', '');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFilter_Normal()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter("Doc Filter", 'Order');
        Observer.Observe('get', P.Filter.GetFilter("Doc Filter"));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('get', 'Order');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,10:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFilter_NotEq()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter("Doc Filter", '<>Order');
        Observer.Observe('get', P.Filter.GetFilter("Doc Filter"));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '2,Order,111:P:1;P:1;P:2;');
        Observer.Expect('get', '<>1');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,101:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFilter_Empty()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.GoToKey(2);
        P.Filter.SetFilter("Doc Filter", 'Order');
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Filter.SetFilter("Doc Filter", '');
        Observer.Observe('get', P.Filter.GetFilter("Doc Filter"));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,10:P:1;P:1;P:2;P:1;');
        Observer.Expect('get', 'Order');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,10:');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFilter_NormalFirst()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.Filter.SetFilter("Doc Filter", 'Order');
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.First();
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,10:P:1;P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,10:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_ReadGo3()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_StayEqRow1()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_StayEqBoolRow1()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_StayEmptyRow1()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_StayNormalRow1()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_FilterGo5()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_GoMiss()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '1,Quote,111:P:1;');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Go3GoMiss()
    var
        P: TestPage "XA HXT Plain";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:P:1;P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '3,Return Order,111:P:3;');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_ReadGo3()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_StayEqRow1()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:R:1;R:2;R:3;R:4;R:5;R:6;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_StayEqBoolRow1()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:R:1;R:2;R:3;R:4;R:5;R:6;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_StayEmptyRow1()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:R:1;R:2;R:3;R:4;R:5;R:6;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_StayNormalRow1()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:R:1;R:4;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_FilterGo5()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_GoMiss()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '1,Quote,111:P:1;');
        Observer.Verify();
    end;

    [Test]
    procedure RowOwn_Go3GoMiss()
    var
        P: TestPage "XA HXT RowOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:P:1;P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '3,Return Order,111:P:3;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_ReadGo3()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:C:2;P:2;C:3;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_StayEqRow1()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_StayEqBoolRow1()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_StayEmptyRow1()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_StayNormalRow1()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_FilterGo5()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:C:5;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_GoMiss()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:C:2;P:2;C:3;P:3;C:4;P:4;C:5;P:5;C:6;P:6;C:1;');
        Observer.Expect('part', '1,Quote,111:P:1;');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwn_Go3GoMiss()
    var
        P: TestPage "XA HXT CurrOwn";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:C:1;P:1;C:2;P:2;C:3;P:3;C:4;P:4;C:5;P:5;C:6;P:6;C:3;');
        Observer.Expect('part', '3,Return Order,111:P:3;');
        Observer.Verify();
    end;

    [Test]
    procedure Both_ReadGo3()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:R:2;R:2;C:2;P:2;R:3;R:3;C:3;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_StayEqRow1()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_StayEqBoolRow1()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_StayEmptyRow1()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:R:1;R:2;R:3;R:4;R:5;R:6;R:1;R:1;C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_StayNormalRow1()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:R:1;R:4;R:1;R:1;C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_FilterGo5()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:R:5;R:5;C:5;P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Both_GoMiss()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:R:2;R:2;C:2;P:2;R:3;R:3;C:3;P:3;R:4;R:4;C:4;P:4;R:5;R:5;C:5;P:5;R:6;R:6;C:6;P:6;R:1;R:1;C:1;');
        Observer.Expect('part', '1,Quote,111:P:1;');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Go3GoMiss()
    var
        P: TestPage "XA HXT Both";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:R:1;R:1;C:1;P:1;R:2;R:2;C:2;P:2;R:3;R:3;C:3;P:3;R:4;R:4;C:4;P:4;R:5;R:5;C:5;P:5;R:6;R:6;C:6;P:6;R:3;R:3;C:3;');
        Observer.Expect('part', '3,Return Order,111:P:3;');
        Observer.Verify();
    end;

    [Test]
    procedure Find_ReadGo3()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_StayEqRow1()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:F:-;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_StayEqBoolRow1()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:F:-;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_StayEmptyRow1()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:F:-;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_StayNormalRow1()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:F:-;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_FilterGo5()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Find_GoMiss()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '1,Quote,111:P:1;');
        Observer.Verify();
    end;

    [Test]
    procedure Find_Go3GoMiss()
    var
        P: TestPage "XA HXT Find";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:P:1;P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '3,Return Order,111:P:3;');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_ReadGo3()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_StayEqRow1()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:F:-;N:1;N:1;N:1;N:1;N:1;N:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_StayEqBoolRow1()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:F:-;N:1;N:1;N:1;N:1;N:1;N:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_StayEmptyRow1()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:F:-;N:1;N:1;N:1;N:1;N:1;N:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_StayNormalRow1()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:F:-;N:1;N:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_FilterGo5()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_GoMiss()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '1,Quote,111:P:1;');
        Observer.Verify();
    end;

    [Test]
    procedure FindNext_Go3GoMiss()
    var
        P: TestPage "XA HXT FindNext";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:P:1;P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '3,Return Order,111:P:3;');
        Observer.Verify();
    end;

    [Test]
    procedure Const_ReadGo3()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_StayEqRow1()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_StayEqBoolRow1()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_StayEmptyRow1()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_StayNormalRow1()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_FilterGo5()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Const_GoMiss()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '1,Quote,111:P:1;');
        Observer.Verify();
    end;

    [Test]
    procedure Const_Go3GoMiss()
    var
        P: TestPage "XA HXT Const";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:P:1;P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '3,Return Order,111:P:3;');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_ReadGo3()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_StayEqRow1()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_StayEqBoolRow1()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_StayEmptyRow1()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_StayNormalRow1()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_FilterGo5()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_GoMiss()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', ',,:P:1;');
        Observer.Verify();
    end;

    [Test]
    procedure ConstMiss_Go3GoMiss()
    var
        P: TestPage "XA HXT ConstMiss";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:P:1;P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', ',,:P:3;');
        Observer.Verify();
    end;

    [Test]
    procedure Term_ReadGo3()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_StayEqRow1()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_StayEqBoolRow1()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_StayEmptyRow1()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_StayNormalRow1()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_FilterGo5()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Term_GoMiss()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '1,Quote,111:P:1;');
        Observer.Verify();
    end;

    [Test]
    procedure Term_Go3GoMiss()
    var
        P: TestPage "XA HXT Term";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:P:1;P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '3,Return Order,111:P:3;');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_ReadGo3()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;Q:2;P:3;Q:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Expect('second', '3,Return Order:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_StayEqRow1()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Expect('second', '1,Quote:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_StayEqBoolRow1()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Expect('second', '1,Quote:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_StayEmptyRow1()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Expect('second', '1,Quote:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_StayNormalRow1()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Expect('second', '1,Quote:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_FilterGo5()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:5;Q:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Expect('second', '5,Order:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_GoMiss()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:P:2;Q:2;P:3;Q:3;P:4;Q:4;P:5;Q:5;P:6;Q:6;');
        Observer.Expect('part', '1,Quote,111:P:1;Q:1;');
        Observer.Expect('second', '1,Quote:');
        Observer.Verify();
    end;

    [Test]
    procedure Prov_Go3GoMiss()
    var
        P: TestPage "XA HXT Prov";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Observer.Observe('second', P.SecondPart.IdCtl.Value() + ',' + P.SecondPart.DocCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:P:1;Q:1;P:2;Q:2;P:3;Q:3;P:4;Q:4;P:5;Q:5;P:6;Q:6;');
        Observer.Expect('part', '3,Return Order,111:P:3;Q:3;');
        Observer.Expect('second', '3,Return Order:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_ReadGo3()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:L:2;L:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_StayEqRow1()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,0:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_StayEqBoolRow1()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,0:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_StayEmptyRow1()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,0:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_StayNormalRow1()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,0:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_FilterGo5()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:L:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_GoMiss()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:L:2;L:3;L:4;L:5;L:6;');
        Observer.Expect('part', '1,Quote,111:L:1;');
        Observer.Verify();
    end;

    [Test]
    procedure ListC_Go3GoMiss()
    var
        P: TestPage "XA HXT ListC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:L:1;L:2;L:3;L:4;L:5;L:6;');
        Observer.Expect('part', '3,Return Order,111:L:3;');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_ReadGo3()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:L:2;L:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_StayEqRow1()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_StayEqBoolRow1()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_StayEmptyRow1()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_StayNormalRow1()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_FilterGo5()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:L:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_GoMiss()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:L:2;L:3;L:4;L:5;L:6;');
        Observer.Expect('part', '1,Quote,111:L:1;');
        Observer.Verify();
    end;

    [Test]
    procedure ListCN_Go3GoMiss()
    var
        P: TestPage "XA HXT ListCN";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:L:1;L:2;L:3;L:4;L:5;L:6;');
        Observer.Expect('part', '3,Return Order,111:L:3;');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_ReadGo3()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_StayEqRow1()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_StayEqBoolRow1()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_StayEmptyRow1()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_StayNormalRow1()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_FilterGo5()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_GoMiss()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '1,Quote,111:P:1;');
        Observer.Verify();
    end;

    [Test]
    procedure CardC_Go3GoMiss()
    var
        P: TestPage "XA HXT CardC";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:P:1;P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '3,Return Order,111:P:3;');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_ReadGo3()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Add(P.IdCtl.Value());
        Log.Add(P.InfoPart.IdCtl.Value());
        Log.Take();
        P.GoToKey(3);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '3:P:2;P:3;');
        Observer.Expect('part', '3,Return Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_StayEqRow1()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_StayEqBoolRow1()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_StayEmptyRow1()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Log.Take();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', '&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_StayNormalRow1()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('get', P.Filter.GetFilter(DocType) + '&' + P.Filter.GetFilter(IsHist));
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('get', 'Quote&');
        Observer.Expect('stay', '1:P:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_FilterGo5()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.Filter.SetFilter(DocType, 'Order');
        Log.Take();
        P.GoToKey(5);
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('go', '5:P:5;');
        Observer.Expect('part', '5,Order,111:');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_GoMiss()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '1:P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '1,Quote,111:P:1;');
        Observer.Verify();
    end;

    [Test]
    procedure Flow_Go3GoMiss()
    var
        P: TestPage "XA HXT Flow";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Log.Take();
        P.GoToKey(3);
        Log.Take();
        Observer.Observe('found', Format(P.GoToKey(99), 0, 9));
        Observer.Observe('go', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('found', 'false');
        Observer.Expect('go', '3:P:1;P:2;P:3;P:4;P:5;P:6;');
        Observer.Expect('part', '3,Return Order,111:P:3;');
        Observer.Verify();
    end;

    [Test]
    procedure PlainMod_EqRow1()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainMod_EqBoolRow1()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainMod_EmptyRow1()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainMod_NormalRow1()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDel_EqRow1()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.Delete();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDel_EqBoolRow1()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.Delete();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDel_EmptyRow1()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.Delete();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainDel_NormalRow1()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.Delete();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:P:1;P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainIns_EqRow1()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(1);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 1;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainIns_EqBoolRow1()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(1);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 1;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainIns_EmptyRow1()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(1);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 1;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure PlainIns_NormalRow1()
    var
        P: TestPage "XA HXT Plain";
        Line: Record "XA HXT Line";
    begin
        Initialize(1);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 1;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:P:1;');
        Observer.Expect('stay', '1:');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnMod_EqRow1()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:C:1;P:1;P:1;');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnMod_EqBoolRow1()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:C:1;P:1;P:1;');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnMod_EmptyRow1()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:C:1;P:1;P:1;C:1;');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnMod_NormalRow1()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.DocType := Line.DocType::"Return Order";
        Line.Modify();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:C:1;P:1;P:1;');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnDel_EqRow1()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.Delete();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:C:1;P:1;P:1;');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnDel_EqBoolRow1()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.Delete();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:C:1;P:1;P:1;');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnDel_EmptyRow1()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.Delete();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:C:1;P:1;P:1;C:1;');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnDel_NormalRow1()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(0);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Get(1);
        Line.Delete();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', '1,Quote,111:C:1;P:1;P:1;');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', '1,Quote,111:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnIns_EqRow1()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(1);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 1;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(DocType, '=Order');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:C:1;P:1;');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnIns_EqBoolRow1()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(1);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 1;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(IsHist, '=0');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:C:1;P:1;');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnIns_EmptyRow1()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(1);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 1;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(DocType, '');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:C:1;P:1;C:1;');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    [Test]
    procedure CurrOwnIns_NormalRow1()
    var
        P: TestPage "XA HXT CurrOwn";
        Line: Record "XA HXT Line";
    begin
        Initialize(1);
        P.OpenEdit();
        Log.Take();
        P.Fill.Invoke();
        Observer.Observe('before', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        Line.Init();
        Line.Id := 1;
        Line.DocType := Line.DocType::"Return Order";
        Line.Insert();
        P.Filter.SetFilter(DocType, 'Quote');
        Observer.Observe('stay', P.IdCtl.Value() + ':' + Log.Take());
        Observer.Observe('part', P.InfoPart.IdCtl.Value() + ',' + P.InfoPart.DocCtl.Value() + ',' + P.InfoPart.QtyCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Expect('before', ',,:C:1;P:1;');
        Observer.Expect('stay', '1:C:1;');
        Observer.Expect('part', ',,:');
        Observer.Verify();
    end;

    local procedure Initialize(Skip: Integer)
    var
        Line: Record "XA HXT Line";
        Entry: Record "XA HXT Entry";
        Doc: Integer;
        Id: Integer;
    begin
        Line.DeleteAll();
        Entry.DeleteAll();
        for Id := 1 to 6 do
            for Doc := 0 to 2 do begin
                Entry."Entry No." += 1;
                Entry."Line Id" := Id;
                Entry.DocType := Enum::"XA HXT Doc".FromInteger(Doc);
                Entry.Amount := Power(10, Doc);
                Entry.Insert();
            end;
        Log.SkipRow(Skip);
        Log.Take();
        ClearLastError();
    end;
}
