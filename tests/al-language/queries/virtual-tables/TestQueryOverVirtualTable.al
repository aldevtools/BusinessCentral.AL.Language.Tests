// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-open-method
// Scope: in-scope
// Facts: Query.Open over a system table. BC refuses a query over a table it computes ("virtual table") when the query
//        is opened, not when it is compiled. Some tables it computes elsewhere open as an ordinary table does.
// Probe: every table below was opened on a local BC 28.5 service tier; other BC versions are checked by CI.
// Tables: Cloud scope.

query 61890 "VTQ 2000000004"
{
    elements
    {
        dataitem(Rows; "Permission Set")
        {
            column(Value; "Role ID") { }
        }
    }
}

query 61891 "VTQ 2000000005"
{
    elements
    {
        dataitem(Rows; "Permission")
        {
            column(Value; "Role ID") { }
        }
    }
}

query 61892 "VTQ 2000000007"
{
    elements
    {
        dataitem(Rows; "Date")
        {
            column(Value; "Period Type") { }
        }
    }
}

query 61893 "VTQ 2000000009"
{
    elements
    {
        dataitem(Rows; "Session")
        {
            column(Value; "Connection ID") { }
        }
    }
}

query 61894 "VTQ 2000000026"
{
    elements
    {
        dataitem(Rows; "Integer")
        {
            column(Value; "Number") { }
        }
    }
}

query 61895 "VTQ 2000000038"
{
    elements
    {
        dataitem(Rows; "AllObj")
        {
            column(Value; "Object Type") { }
        }
    }
}

query 61896 "VTQ 2000000039"
{
    elements
    {
        dataitem(Rows; "Printer")
        {
            column(Value; "ID") { }
        }
    }
}

query 61897 "VTQ 2000000040"
{
    elements
    {
        dataitem(Rows; "License Information")
        {
            column(Value; "Line No.") { }
        }
    }
}

query 61898 "VTQ 2000000041"
{
    elements
    {
        dataitem(Rows; "Field")
        {
            column(Value; "TableNo") { }
        }
    }
}

query 61899 "VTQ 2000000043"
{
    elements
    {
        dataitem(Rows; "License Permission")
        {
            column(Value; "Object Type") { }
        }
    }
}

query 61900 "VTQ 2000000045"
{
    elements
    {
        dataitem(Rows; "Windows Language")
        {
            column(Value; "Language ID") { }
        }
    }
}

query 61901 "VTQ 2000000049"
{
    elements
    {
        dataitem(Rows; "Code Coverage")
        {
            column(Value; "Object Type") { }
        }
    }
}

query 61902 "VTQ 2000000050"
{
    elements
    {
        dataitem(Rows; "Language Selection")
        {
            column(Value; "Name") { }
        }
    }
}

query 61903 "VTQ 2000000058"
{
    elements
    {
        dataitem(Rows; "AllObjWithCaption")
        {
            column(Value; "Object Type") { }
        }
    }
}

query 61904 "VTQ 2000000063"
{
    elements
    {
        dataitem(Rows; "Key")
        {
            column(Value; "TableNo") { }
        }
    }
}

query 61905 "VTQ 2000000085"
{
    elements
    {
        dataitem(Rows; "All Profile Extension")
        {
            column(Value; "App ID") { }
        }
    }
}

query 61906 "VTQ 2000000110"
{
    elements
    {
        dataitem(Rows; "Active Session")
        {
            column(Value; "Server Instance ID") { }
        }
    }
}

query 61907 "VTQ 2000000136"
{
    elements
    {
        dataitem(Rows; "Table Metadata")
        {
            column(Value; "ID") { }
        }
    }
}

query 61908 "VTQ 2000000137"
{
    elements
    {
        dataitem(Rows; "CodeUnit Metadata")
        {
            column(Value; "ID") { }
        }
    }
}

query 61909 "VTQ 2000000138"
{
    elements
    {
        dataitem(Rows; "Page Metadata")
        {
            column(Value; "ID") { }
        }
    }
}

query 61910 "VTQ 2000000139"
{
    elements
    {
        dataitem(Rows; "Report Metadata")
        {
            column(Value; "ID") { }
        }
    }
}

query 61911 "VTQ 2000000140"
{
    elements
    {
        dataitem(Rows; "Event Subscription")
        {
            column(Value; "Subscriber Codeunit ID") { }
        }
    }
}

query 61912 "VTQ 2000000141"
{
    elements
    {
        dataitem(Rows; "Table Relations Metadata")
        {
            column(Value; "Table ID") { }
        }
    }
}

query 61913 "VTQ 2000000142"
{
    elements
    {
        dataitem(Rows; "Query Metadata")
        {
            column(Value; "ID") { }
        }
    }
}

query 61914 "VTQ 2000000143"
{
    elements
    {
        dataitem(Rows; "Page Action")
        {
            column(Value; "Page ID") { }
        }
    }
}

query 61915 "VTQ 2000000153"
{
    elements
    {
        dataitem(Rows; "NAV App Installed App")
        {
            column(Value; "App ID") { }
        }
    }
}

query 61916 "VTQ 2000000154"
{
    elements
    {
        dataitem(Rows; "Database Locks")
        {
            column(Value; "Transaction ID") { }
        }
    }
}

query 61917 "VTQ 2000000164"
{
    elements
    {
        dataitem(Rows; "Time Zone")
        {
            column(Value; "No.") { }
        }
    }
}

query 61918 "VTQ 2000000167"
{
    elements
    {
        dataitem(Rows; "Aggregate Permission Set")
        {
            column(Value; "Scope") { }
        }
    }
}

query 61919 "VTQ 2000000178"
{
    elements
    {
        dataitem(Rows; "All Profile")
        {
            column(Value; "Scope") { }
        }
    }
}

query 61920 "VTQ 2000000183"
{
    elements
    {
        dataitem(Rows; "Tenant Media Set")
        {
            column(Value; "ID") { }
        }
    }
}

query 61921 "VTQ 2000000184"
{
    elements
    {
        dataitem(Rows; "Tenant Media")
        {
            column(Value; "ID") { }
        }
    }
}

query 61922 "VTQ 2000000192"
{
    elements
    {
        dataitem(Rows; "Page Control Field")
        {
            column(Value; "PageNo") { }
        }
    }
}

query 61923 "VTQ 2000000193"
{
    elements
    {
        dataitem(Rows; "Api Web Service")
        {
            column(Value; "Object Type") { }
        }
    }
}

query 61924 "VTQ 2000000202"
{
    elements
    {
        dataitem(Rows; "All Control Fields")
        {
            column(Value; "Object Type") { }
        }
    }
}

query 61925 "VTQ 2000000203"
{
    elements
    {
        dataitem(Rows; "Report Data Items")
        {
            column(Value; "Report ID") { }
        }
    }
}

query 61926 "VTQ 2000000211"
{
    elements
    {
        dataitem(Rows; "Feature Key")
        {
            column(Value; "ID") { }
        }
    }
}

query 61927 "VTQ 2000000234"
{
    elements
    {
        dataitem(Rows; "Report Layout List")
        {
            column(Value; "Report ID") { }
        }
    }
}

query 61928 "VTQ 2000000235"
{
    elements
    {
        dataitem(Rows; "Database Wait Statistics")
        {
            column(Value; "Wait Category") { }
        }
    }
}

query 61929 "VTQ 2000000236"
{
    elements
    {
        dataitem(Rows; "Database Missing Indexes")
        {
            column(Value; "Index Handle") { }
        }
    }
}

query 61930 "VTQ 2000000246"
{
    elements
    {
        dataitem(Rows; "All Profile Page Metadata")
        {
            column(Value; "App ID") { }
        }
    }
}

query 61931 "VTQ 2000000250"
{
    elements
    {
        dataitem(Rows; "Metadata Permission Set")
        {
            column(Value; "App ID") { }
        }
    }
}

query 61932 "VTQ 2000000251"
{
    elements
    {
        dataitem(Rows; "Metadata Permission")
        {
            column(Value; "App ID") { }
        }
    }
}

query 61933 "VTQ 2000000252"
{
    elements
    {
        dataitem(Rows; "Metadata Permission Set Rel.")
        {
            column(Value; "App ID") { }
        }
    }
}

query 61934 "VTQ 2000000254"
{
    elements
    {
        dataitem(Rows; "Expanded Permission")
        {
            column(Value; "App ID") { }
        }
    }
}

query 61935 "VTQ 2000000261"
{
    elements
    {
        dataitem(Rows; "Agent Access Control")
        {
            column(Value; "Agent User Security ID") { }
        }
    }
}

query 61936 "VTQ 2000000262"
{
    elements
    {
        dataitem(Rows; "Agent Task")
        {
            column(Value; "ID") { }
        }
    }
}

query 61937 "VTQ 2000000263"
{
    elements
    {
        dataitem(Rows; "Agent Task Message")
        {
            column(Value; "Task ID") { }
        }
    }
}

query 61938 "VTQ 2000000274"
{
    elements
    {
        dataitem(Rows; "Agent Task File")
        {
            column(Value; "Task ID") { }
        }
    }
}

query 61939 "VTQ 2000000275"
{
    elements
    {
        dataitem(Rows; "Agent Task Message Attachment")
        {
            column(Value; "Task ID") { }
        }
    }
}

query 61940 "VTQ 2000000280"
{
    elements
    {
        dataitem(Rows; "XmlPort Metadata")
        {
            column(Value; "ID") { }
        }
    }
}

query 61941 "VTQ 2000000288"
{
    elements
    {
        dataitem(Rows; "Code Coverage Test Lookup")
        {
            column(Value; "Object Type") { }
        }
    }
}

query 61942 "VTQ 2000000289"
{
    elements
    {
        dataitem(Rows; "Code Coverage Tests Run")
        {
            column(Value; "Test ID") { }
        }
    }
}

#if BC28PLUS
query 61943 "VTQ 2000000299"
{
    elements
    {
        dataitem(Rows; "Agent Model")
        {
            column(Value; "Model ID") { }
        }
    }
}
#endif

query 61982 "VTQ 2000000006"
{
    elements
    {
        dataitem(D; "Company") { column(C; "Name") { } }
    }
}

query 61983 "VTQ 2000000053"
{
    elements
    {
        dataitem(D; "Access Control") { column(C; "User Security ID") { } }
    }
}

query 61984 "VTQ 2000000068"
{
    elements
    {
        dataitem(D; "Record Link") { column(C; "Link ID") { } }
    }
}

query 61985 "VTQ 2000000073"
{
    elements
    {
        dataitem(D; "User Personalization") { column(C; "User SID") { } }
    }
}

query 61986 "VTQ 2000000078"
{
    elements
    {
        dataitem(D; "Chart") { column(C; "ID") { } }
    }
}

query 61987 "VTQ 2000000080"
{
    elements
    {
        dataitem(D; "Page Data Personalization") { column(C; "User SID") { } }
    }
}

query 61988 "VTQ 2000000120"
{
    elements
    {
        dataitem(D; "User") { column(C; "User Security ID") { } }
    }
}

query 61989 "VTQ 2000000165"
{
    elements
    {
        dataitem(D; "Tenant Permission Set") { column(C; "App ID") { } }
    }
}

query 61990 "VTQ 2000000166"
{
    elements
    {
        dataitem(D; "Tenant Permission") { column(C; "App ID") { } }
    }
}

query 61991 "VTQ 2000000168"
{
    elements
    {
        dataitem(D; "Tenant Web Service") { column(C; "Object Type") { } }
    }
}

query 61992 "VTQ 2000000175"
{
    elements
    {
        dataitem(D; "Scheduled Task") { column(C; "ID") { } }
    }
}

query 61993 "VTQ 2000000179"
{
    elements
    {
        dataitem(D; "OData Edm Type") { column(C; "Key") { } }
    }
}

query 61994 "VTQ 2000000182"
{
    elements
    {
        dataitem(D; "Media Resources") { column(C; "Code") { } }
    }
}

query 61995 "VTQ 2000000189"
{
    elements
    {
        dataitem(D; "Tenant License State") { column(C; "Start Date") { } }
    }
}

query 61996 "VTQ 2000000196"
{
    elements
    {
        dataitem(D; "Object Options") { column(C; "Parameter Name") { } }
    }
}

query 61997 "VTQ 2000000201"
{
    elements
    {
        dataitem(D; "NAV App Setting") { column(C; "App ID") { } }
    }
}

query 61998 "VTQ 2000000205"
{
    elements
    {
        dataitem(D; "Object Access Intent Override") { column(C; "Object Type") { } }
    }
}

query 61999 "VTQ 2000000232"
{
    elements
    {
        dataitem(D; "Tenant Report Layout") { column(C; "Report ID") { } }
    }
}

query 62000 "VTQ 2000000233"
{
    elements
    {
        dataitem(D; "Tenant Report Layout Selection") { column(C; "Report ID") { } }
    }
}

query 62001 "VTQ 2000000237"
{
    elements
    {
        dataitem(D; "Privacy Notice") { column(C; "ID") { } }
    }
}

query 62002 "VTQ 2000000238"
{
    elements
    {
        dataitem(D; "Privacy Notice Approval") { column(C; "ID") { } }
    }
}

query 62003 "VTQ 2000000253"
{
    elements
    {
        dataitem(D; "Tenant Permission Set Rel.") { column(C; "App ID") { } }
    }
}

query 62004 "VTQ 2000000255"
{
    elements
    {
        dataitem(D; "Signup Context") { column(C; "KeyName") { } }
    }
}

codeunit 61890 "Query Over Virtual Table"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Refusal(): Text
    begin
        exit('A query cannot be based on a virtual table. Please contact your system administrator.');
    end;

    [Test]
    procedure OpenRefused_PermissionSet()
    var
        Q: Query "VTQ 2000000004";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_Permission()
    var
        Q: Query "VTQ 2000000005";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_Date()
    var
        Q: Query "VTQ 2000000007";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_Session()
    var
        Q: Query "VTQ 2000000009";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_Integer()
    var
        Q: Query "VTQ 2000000026";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AllObj()
    var
        Q: Query "VTQ 2000000038";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_Printer()
    var
        Q: Query "VTQ 2000000039";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_LicenseInformation()
    var
        Q: Query "VTQ 2000000040";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_Field()
    var
        Q: Query "VTQ 2000000041";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_LicensePermission()
    var
        Q: Query "VTQ 2000000043";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_WindowsLanguage()
    var
        Q: Query "VTQ 2000000045";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_CodeCoverage()
    var
        Q: Query "VTQ 2000000049";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_LanguageSelection()
    var
        Q: Query "VTQ 2000000050";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AllObjWithCaption()
    var
        Q: Query "VTQ 2000000058";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_Key()
    var
        Q: Query "VTQ 2000000063";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AllProfileExtension()
    var
        Q: Query "VTQ 2000000085";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenAllowed_ActiveSession()
    var
        Q: Query "VTQ 2000000110";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenRefused_TableMetadata()
    var
        Q: Query "VTQ 2000000136";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_CodeUnitMetadata()
    var
        Q: Query "VTQ 2000000137";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_PageMetadata()
    var
        Q: Query "VTQ 2000000138";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ReportMetadata()
    var
        Q: Query "VTQ 2000000139";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_EventSubscription()
    var
        Q: Query "VTQ 2000000140";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_TableRelationsMetadata()
    var
        Q: Query "VTQ 2000000141";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_QueryMetadata()
    var
        Q: Query "VTQ 2000000142";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_PageAction()
    var
        Q: Query "VTQ 2000000143";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenAllowed_NAVAppInstalledApp()
    var
        Q: Query "VTQ 2000000153";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenRefused_DatabaseLocks()
    var
        Q: Query "VTQ 2000000154";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_TimeZone()
    var
        Q: Query "VTQ 2000000164";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AggregatePermissionSet()
    var
        Q: Query "VTQ 2000000167";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AllProfile()
    var
        Q: Query "VTQ 2000000178";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenAllowed_TenantMediaSet()
    var
        Q: Query "VTQ 2000000183";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_TenantMedia()
    var
        Q: Query "VTQ 2000000184";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenRefused_PageControlField()
    var
        Q: Query "VTQ 2000000192";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ApiWebService()
    var
        Q: Query "VTQ 2000000193";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AllControlFields()
    var
        Q: Query "VTQ 2000000202";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ReportDataItems()
    var
        Q: Query "VTQ 2000000203";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_FeatureKey()
    var
        Q: Query "VTQ 2000000211";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ReportLayoutList()
    var
        Q: Query "VTQ 2000000234";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_DatabaseWaitStatistics()
    var
        Q: Query "VTQ 2000000235";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_DatabaseMissingIndexes()
    var
        Q: Query "VTQ 2000000236";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AllProfilePageMetadata()
    var
        Q: Query "VTQ 2000000246";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_MetadataPermissionSet()
    var
        Q: Query "VTQ 2000000250";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_MetadataPermission()
    var
        Q: Query "VTQ 2000000251";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_MetadataPermissionSetRel()
    var
        Q: Query "VTQ 2000000252";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ExpandedPermission()
    var
        Q: Query "VTQ 2000000254";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentAccessControl()
    var
        Q: Query "VTQ 2000000261";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTask()
    var
        Q: Query "VTQ 2000000262";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskMessage()
    var
        Q: Query "VTQ 2000000263";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskFile()
    var
        Q: Query "VTQ 2000000274";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskMessageAttachment()
    var
        Q: Query "VTQ 2000000275";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_XmlPortMetadata()
    var
        Q: Query "VTQ 2000000280";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_CodeCoverageTestLookup()
    var
        Q: Query "VTQ 2000000288";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_CodeCoverageTestsRun()
    var
        Q: Query "VTQ 2000000289";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;
#if BC28PLUS

    [Test]
    procedure OpenRefused_AgentModel()
    var
        Q: Query "VTQ 2000000299";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;
#endif

    [Test]
    procedure OpenAllowed_Company()
    var
        Q: Query "VTQ 2000000006";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_AccessControl()
    var
        Q: Query "VTQ 2000000053";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_RecordLink()
    var
        Q: Query "VTQ 2000000068";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_UserPersonalization()
    var
        Q: Query "VTQ 2000000073";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_Chart()
    var
        Q: Query "VTQ 2000000078";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_PageDataPersonalization()
    var
        Q: Query "VTQ 2000000080";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_User()
    var
        Q: Query "VTQ 2000000120";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_TenantPermissionSet()
    var
        Q: Query "VTQ 2000000165";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_TenantPermission()
    var
        Q: Query "VTQ 2000000166";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_TenantWebService()
    var
        Q: Query "VTQ 2000000168";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_ScheduledTask()
    var
        Q: Query "VTQ 2000000175";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_ODataEdmType()
    var
        Q: Query "VTQ 2000000179";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_MediaResources()
    var
        Q: Query "VTQ 2000000182";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_TenantLicenseState()
    var
        Q: Query "VTQ 2000000189";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_ObjectOptions()
    var
        Q: Query "VTQ 2000000196";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_NAVAppSetting()
    var
        Q: Query "VTQ 2000000201";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_ObjectAccessIntentOverride()
    var
        Q: Query "VTQ 2000000205";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_TenantReportLayout()
    var
        Q: Query "VTQ 2000000232";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_TenantReportLayoutSelection()
    var
        Q: Query "VTQ 2000000233";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_PrivacyNotice()
    var
        Q: Query "VTQ 2000000237";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_PrivacyNoticeApproval()
    var
        Q: Query "VTQ 2000000238";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_TenantPermissionSetRel()
    var
        Q: Query "VTQ 2000000253";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_SignupContext()
    var
        Q: Query "VTQ 2000000255";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;
}
