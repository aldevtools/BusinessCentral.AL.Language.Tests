// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-open-method
// Scope: in-scope
// Facts: Query.Open over a system table. BC refuses a query over a table it computes ("virtual table") when the query
//        is opened, not when it is compiled. Some tables it computes elsewhere open as an ordinary table does.
// Probe: every table below was opened on a local BC 28.5 service tier; other BC versions are checked by CI.
// Tables: OnPrem scope.

query 98796 "VTQ OnPrem 2000000020"
{
    elements
    {
        dataitem(Rows; "Drive")
        {
            column(Value; "Drive") { }
        }
    }
}

query 98797 "VTQ OnPrem 2000000022"
{
    elements
    {
        dataitem(Rows; "File")
        {
            column(Value; "Path") { }
        }
    }
}

query 98798 "VTQ OnPrem 2000000028"
{
    elements
    {
        dataitem(Rows; "Table Information")
        {
            column(Value; "Company Name") { }
        }
    }
}

query 98799 "VTQ OnPrem 2000000029"
{
    elements
    {
        dataitem(Rows; "System Object")
        {
            column(Value; "Object Type") { }
        }
    }
}

query 98800 "VTQ OnPrem 2000000044"
{
    elements
    {
        dataitem(Rows; "Permission Range")
        {
            column(Value; "Object Type") { }
        }
    }
}

query 98801 "VTQ OnPrem 2000000048"
{
    elements
    {
        dataitem(Rows; "Database")
        {
            column(Value; "Database Name") { }
        }
    }
}

query 98802 "VTQ OnPrem 2000000055"
{
    elements
    {
        dataitem(Rows; "SID - Account ID")
        {
            column(Value; "SID") { }
        }
    }
}

query 98803 "VTQ OnPrem 2000000097"
{
    elements
    {
        dataitem(Rows; "API Webhook Entity")
        {
            column(Value; "Publisher") { }
        }
    }
}

query 98804 "VTQ OnPrem 2000000103"
{
    elements
    {
        dataitem(Rows; "Debugger Watch Value")
        {
            column(Value; "Call Stack ID") { }
        }
    }
}

query 98805 "VTQ OnPrem 2000000112"
{
    elements
    {
        dataitem(Rows; "Server Instance")
        {
            column(Value; "Server Instance ID") { }
        }
    }
}

query 98806 "VTQ OnPrem 2000000135"
{
    elements
    {
        dataitem(Rows; "Table Synch. Setup")
        {
            column(Value; "Table ID") { }
        }
    }
}

query 98807 "VTQ OnPrem 2000000157"
{
    elements
    {
        dataitem(Rows; "NAV App Extra")
        {
            column(Value; "Runtime Package ID") { }
        }
    }
}

query 98808 "VTQ OnPrem 2000000171"
{
    elements
    {
        dataitem(Rows; "Page Table Field")
        {
            column(Value; "Page ID") { }
        }
    }
}

query 98809 "VTQ OnPrem 2000000172"
{
    elements
    {
        dataitem(Rows; "Table Field Types")
        {
            column(Value; "Type ID") { }
        }
    }
}

query 98810 "VTQ OnPrem 2000000181"
{
    elements
    {
        dataitem(Rows; "Media")
        {
            column(Value; "ID") { }
        }
    }
}

query 98811 "VTQ OnPrem 2000000204"
{
    elements
    {
        dataitem(Rows; "Page Info And Fields")
        {
            column(Value; "Current Form ID") { }
        }
    }
}

query 98812 "VTQ OnPrem 2000000206"
{
    elements
    {
        dataitem(Rows; "Published Application")
        {
            column(Value; "Runtime Package ID") { }
        }
    }
}

query 98813 "VTQ OnPrem 2000000207"
{
    elements
    {
        dataitem(Rows; "Application Object Metadata")
        {
            column(Value; "Runtime Package ID") { }
        }
    }
}

query 98814 "VTQ OnPrem 2000000212"
{
    elements
    {
        dataitem(Rows; "Installed Application")
        {
            column(Value; "Runtime Package ID") { }
        }
    }
}

query 98815 "VTQ OnPrem 2000000223"
{
    elements
    {
        dataitem(Rows; "Designed Query Obj")
        {
            column(Value; "Object ID") { }
        }
    }
}

query 98816 "VTQ OnPrem 2000000225"
{
    elements
    {
        dataitem(Rows; "Designed Query Management")
        {
            column(Value; "Object ID") { }
        }
    }
}

query 98817 "VTQ OnPrem 2000000227"
{
    elements
    {
        dataitem(Rows; "Extension Execution Info")
        {
            column(Value; "Form ID") { }
        }
    }
}

query 98818 "VTQ OnPrem 2000000229"
{
    elements
    {
        dataitem(Rows; "Report Printer")
        {
            column(Value; "ID") { }
        }
    }
}

query 98819 "VTQ OnPrem 2000000243"
{
    elements
    {
        dataitem(Rows; "Ext. Business Event Definition")
        {
            column(Value; "App Id") { }
        }
    }
}

query 98820 "VTQ OnPrem 2000000244"
{
    elements
    {
        dataitem(Rows; "Extension Database Snapshot")
        {
            column(Value; "App Id") { }
        }
    }
}

#if BC28PLUS
query 98821 "VTQ OnPrem 2000000247"
{
    elements
    {
        dataitem(Rows; "Agent Task Consumption")
        {
            column(Value; "Task Id") { }
        }
    }
}
#endif

query 98822 "VTQ OnPrem 2000000260"
{
    elements
    {
        dataitem(Rows; "Agent")
        {
            column(Value; "User Security ID") { }
        }
    }
}

query 98823 "VTQ OnPrem 2000000264"
{
    elements
    {
        dataitem(Rows; "Agent Task Memory Entry")
        {
            column(Value; "Task ID") { }
        }
    }
}

query 98824 "VTQ OnPrem 2000000276"
{
    elements
    {
        dataitem(Rows; "Agent Task Timeline Step")
        {
            column(Value; "Task ID") { }
        }
    }
}

query 98825 "VTQ OnPrem 2000000277"
{
    elements
    {
        dataitem(Rows; "Agent Task Timeline Step Det.")
        {
            column(Value; "Task ID") { }
        }
    }
}

query 98826 "VTQ OnPrem 2000000278"
{
    elements
    {
        dataitem(Rows; "Agent Task Timeline")
        {
            column(Value; "Task ID") { }
        }
    }
}

query 98827 "VTQ OnPrem 2000000282"
{
    elements
    {
        dataitem(Rows; "Agent Task Log Entry")
        {
            column(Value; "Task ID") { }
        }
    }
}

#if BC28PLUS
query 98828 "VTQ OnPrem 2000000300"
{
    elements
    {
        dataitem(Rows; "Database Index")
        {
            column(Value; "TableId") { }
        }
    }
}
#endif

codeunit 98796 "Query Over Virtual Table OnPr"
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
    procedure OpenRefused_Drive()
    var
        Q: Query "VTQ OnPrem 2000000020";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_File()
    var
        Q: Query "VTQ OnPrem 2000000022";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_TableInformation()
    var
        Q: Query "VTQ OnPrem 2000000028";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_SystemObject()
    var
        Q: Query "VTQ OnPrem 2000000029";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_PermissionRange()
    var
        Q: Query "VTQ OnPrem 2000000044";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_Database()
    var
        Q: Query "VTQ OnPrem 2000000048";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_SIDAccountID()
    var
        Q: Query "VTQ OnPrem 2000000055";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_APIWebhookEntity()
    var
        Q: Query "VTQ OnPrem 2000000097";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_DebuggerWatchValue()
    var
        Q: Query "VTQ OnPrem 2000000103";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenAllowed_ServerInstance()
    var
        Q: Query "VTQ OnPrem 2000000112";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenRefused_TableSynchSetup()
    var
        Q: Query "VTQ OnPrem 2000000135";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_NAVAppExtra()
    var
        Q: Query "VTQ OnPrem 2000000157";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_PageTableField()
    var
        Q: Query "VTQ OnPrem 2000000171";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_TableFieldTypes()
    var
        Q: Query "VTQ OnPrem 2000000172";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenAllowed_Media()
    var
        Q: Query "VTQ OnPrem 2000000181";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenRefused_PageInfoAndFields()
    var
        Q: Query "VTQ OnPrem 2000000204";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenAllowed_PublishedApplication()
    var
        Q: Query "VTQ OnPrem 2000000206";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_ApplicationObjectMetadata()
    var
        Q: Query "VTQ OnPrem 2000000207";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenAllowed_InstalledApplication()
    var
        Q: Query "VTQ OnPrem 2000000212";
    begin
        Assert.IsTrue(Q.Open(), 'Open');
        Q.Close();
    end;

    [Test]
    procedure OpenRefused_DesignedQueryObj()
    var
        Q: Query "VTQ OnPrem 2000000223";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_DesignedQueryManagement()
    var
        Q: Query "VTQ OnPrem 2000000225";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ExtensionExecutionInfo()
    var
        Q: Query "VTQ OnPrem 2000000227";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ReportPrinter()
    var
        Q: Query "VTQ OnPrem 2000000229";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ExtBusinessEventDefinition()
    var
        Q: Query "VTQ OnPrem 2000000243";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_ExtensionDatabaseSnapshot()
    var
        Q: Query "VTQ OnPrem 2000000244";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;
#if BC28PLUS

    [Test]
    procedure OpenRefused_AgentTaskConsumption()
    var
        Q: Query "VTQ OnPrem 2000000247";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;
#endif

    [Test]
    procedure OpenRefused_Agent()
    var
        Q: Query "VTQ OnPrem 2000000260";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskMemoryEntry()
    var
        Q: Query "VTQ OnPrem 2000000264";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskTimelineStep()
    var
        Q: Query "VTQ OnPrem 2000000276";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskTimelineStepDet()
    var
        Q: Query "VTQ OnPrem 2000000277";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskTimeline()
    var
        Q: Query "VTQ OnPrem 2000000278";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;

    [Test]
    procedure OpenRefused_AgentTaskLogEntry()
    var
        Q: Query "VTQ OnPrem 2000000282";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;
#if BC28PLUS

    [Test]
    procedure OpenRefused_DatabaseIndex()
    var
        Q: Query "VTQ OnPrem 2000000300";
    begin
        asserterror Q.Open();
        Assert.AreEqual(Refusal(), GetLastErrorText(), 'the refusal of Open');
        Assert.AreEqual('DB:Ok', GetLastErrorCode(), 'the code of the refusal');
    end;
#endif
}
