// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Objects of "QXE Query Execute Reuse". Each test has query objects of its own, so that no test sees another test's use.

// local object: own rows, so that the number of lines of a saved file is known.
table 69966 "QXE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: read and write on the rows, and no Execute on any query.
permissionset 69966 "QXE Data Only"
{
    Assignable = true;
    Permissions = tabledata "QXE Row" = RIMD;
}

// local object: query of one test, with an OnBeforeOpen trigger.
query 69966 "QXE Trigger Fresh"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }

    trigger OnBeforeOpen()
    begin
    end;
}

// local object: query of one test, without a trigger.
query 69967 "QXE Plain Fresh"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }
}

// local object: query of one test, with an OnBeforeOpen trigger.
query 69968 "QXE Trigger Opened Save"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }

    trigger OnBeforeOpen()
    begin
    end;
}

// local object: query of one test, without a trigger.
query 69969 "QXE Plain Opened Save"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }
}

// local object: query of one test, without a trigger.
query 69970 "QXE Plain Read Save"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }
}

// local object: query of one test, without a trigger.
query 69971 "QXE Plain Saved Read"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }
}

// local object: query of one test, with an OnBeforeOpen trigger.
query 69972 "QXE Trigger Opened Read"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }

    trigger OnBeforeOpen()
    begin
    end;
}

// local object: query of one test, with an OnBeforeOpen trigger.
query 69973 "QXE Trigger Filtered"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }

    trigger OnBeforeOpen()
    begin
    end;
}

// local object: query of one test, without a trigger.
query 69974 "QXE Plain Denied Read"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }
}

// local object: the query of a test that is used with full permissions.
query 69975 "QXE Trigger Used Twin"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }

    trigger OnBeforeOpen()
    begin
    end;
}

// local object: the query of the same test that is not used before, equal to its twin.
query 69976 "QXE Trigger Unused Twin"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }

    trigger OnBeforeOpen()
    begin
    end;
}

// local object: query of one test, without a trigger.
query 69977 "QXE Plain Unused Result"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }
}

// local object: query of one test, without a trigger.
query 69978 "QXE Plain Read Read"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }
}

// local object: query of one test, without a trigger.
query 69979 "QXE Plain Saved Save"
{
    elements { dataitem(R; "QXE Row") { column(Id; Id) { } } }
}
