using Microsoft.Purchases.Document;
using System.TestLibraries.Security.AccessControl;

codeunit 97804 "Repro FF Perm Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Assert";
        PermissionsMock: Codeunit "Permissions Mock";

    [Test]
    procedure ATemporaryHolderCountsTheLinesWithoutLineRead()
    var
        TempHolder: Record "Repro FF Holder" temporary;
        PurchaseLine: Record "Purchase Line";
    begin
        AddTwoPurchaseLines();
        TempHolder.Code := 'REPRO-FF';
        TempHolder.Insert();
        PermissionsMock.Start();
        PermissionsMock.Set('REPRO FF HOLDER');
        Assert.IsFalse(PurchaseLine.ReadPermission(), 'Read on Purchase Line');

        TempHolder.CalcFields("Purchase Lines");

        Assert.AreEqual(2, TempHolder."Purchase Lines", 'Purchase Lines');
        PermissionsMock.Stop();
    end;

    [Test]
    procedure AStoredHolderWithoutLineReadGetsAnError()
    var
        Holder: Record "Repro FF Holder";
        PurchaseLine: Record "Purchase Line";
    begin
        AddTwoPurchaseLines();
        Holder.Code := 'REPRO-FF';
        Holder.Insert();
        PermissionsMock.Start();
        PermissionsMock.Set('REPRO FF HOLDER');
        Assert.IsFalse(PurchaseLine.ReadPermission(), 'Read on Purchase Line');

        asserterror Holder.CalcFields("Purchase Lines");

        Assert.ExpectedErrorCode('DB:ClientReadDenied');
        PermissionsMock.Stop();
    end;

    [Test]
    procedure ATemporaryHolderCountsTheLinesWhenTheReadSetIsExcluded()
    var
        TempHolder: Record "Repro FF Holder" temporary;
        PurchaseLine: Record "Purchase Line";
    begin
        AddTwoPurchaseLines();
        TempHolder.Code := 'REPRO-FF';
        TempHolder.Insert();
        PermissionsMock.Start();
        PermissionsMock.Set('REPRO FF NOPL');
        Assert.IsFalse(PurchaseLine.ReadPermission(), 'Read on Purchase Line');

        TempHolder.CalcFields("Purchase Lines");

        Assert.AreEqual(2, TempHolder."Purchase Lines", 'Purchase Lines');
        PermissionsMock.Stop();
    end;

    local procedure AddTwoPurchaseLines()
    var
        PurchaseLine: Record "Purchase Line";
        LineNo: Integer;
    begin
        // A test that raises no error leaves its rows behind.
        PurchaseLine.SetRange("Document No.", 'REPRO-FF');
        PurchaseLine.DeleteAll();
        PurchaseLine.Reset();
        for LineNo := 1 to 2 do begin
            PurchaseLine.Init();
            PurchaseLine."Document Type" := PurchaseLine."Document Type"::Order;
            PurchaseLine."Document No." := 'REPRO-FF';
            PurchaseLine."Line No." := LineNo * 10000;
            PurchaseLine.Insert();
        end;
    end;
}
