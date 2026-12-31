// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-object
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-dataitemtablefilter-property
// Scope: in-scope
// Fixtures used: Assert; own tables 87190 to 87192, codeunits 87194 and 87195, queries 87471 to 87493
// local object: the FlowFields, the join chain and the table filter are what is under test
// Probe (al-runner issue 6924): columns over FlowFields of the deepest data item of a chain, when that data item has a DataItemTableFilter, and when
//   the query groups with a Method = Count column. LTQOJOuterFlowBelowJoin.Codeunit.al has chains of three data items without these two.
// Cells: Query_<chain>_<join>_<table filter>_<Plain or Count>_<filter on the columns>_Rows.
//   Chain4: invoice header > line > shipment line > order header (the header table again); Chain3 starts at the line, Chain2 at the shipment line.
//   Join: Default = no SqlJoinType. TableFilter: DataItemTableFilter = Type = const(Order) on the order header. Count: a Method = Count column on it.
//   NoOrderBy: Chain4_Default_TableFilter_Count without OrderBy, one invoice.
//   A row is <invoice>/<shipment>><type>:<order>[<All Done>,<Line Count>,<Has Done>,<Flag>]*<count>. A missing order header gives the defaults of its columns.
//   "All Done" is a min() over a Boolean, "Line Count" a count(), "Has Done" an exist().
// Results: measured on 27.5, 28.5 and 29.0, the same on all three.
// Not measured: RightOuterJoin and FullOuterJoin, a filter() element, a ColumnFilter, a FlowFilter, SaveAsXml and SaveAsCsv, other methods than Count.
// BC versions: 27, 28, 29

table 87190 "QTF Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Type; Option) { OptionMembers = Invoice,Order; }
        field(2; "No."; Code[10]) { }
        field(3; Flag; Boolean) { }
        field(10; "All Done"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = min("QTF Line".Done where(Type = field(Type), "Document No." = field("No."), Kind = filter(<> 0)));
            Editable = false;
        }
        field(11; "Line Count"; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("QTF Line" where(Type = field(Type), "Document No." = field("No.")));
            Editable = false;
        }
        field(12; "Has Done"; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("QTF Line" where(Type = field(Type), "Document No." = field("No."), Done = const(true)));
            Editable = false;
        }
    }

    keys { key(PK; Type, "No.") { Clustered = true; } }
}

table 87191 "QTF Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Type; Option) { OptionMembers = Invoice,Order; }
        field(2; "Document No."; Code[10]) { }
        field(3; "Line No."; Integer) { }
        field(4; "Shipment No."; Code[10]) { }
        field(5; "Shipment Line No."; Integer) { }
        field(6; Done; Boolean) { }
        field(7; Kind; Integer) { }
    }

    keys { key(PK; Type, "Document No.", "Line No.") { Clustered = true; } }
}

table 87192 "QTF Shipment Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; "Order No."; Code[10]) { }
    }

    keys { key(PK; "No.", "Line No.") { Clustered = true; } }
}

query 87471 "QTF C4 Default TF Plain"
{
    QueryType = Normal;
    OrderBy = ascending(InvoiceNo), ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(Invoice; "QTF Header")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(InvoiceType; Type) { }
            column(InvoiceNo; "No.") { }
            dataitem(InvoiceLine; "QTF Line")
            {
                DataItemLink = Type = Invoice.Type, "Document No." = Invoice."No.";
                column(ShipmentNo; "Shipment No.") { }
                dataitem(ShipmentLine; "QTF Shipment Line")
                {
                    DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                    dataitem(OrderHeader; "QTF Header")
                    {
                        DataItemLink = "No." = ShipmentLine."Order No.";
                        DataItemTableFilter = Type = const(Order);
                        column(OrderType; Type) { }
                        column(OrderNo; "No.") { }
                        column(AllDone; "All Done") { }
                        column(LineCount; "Line Count") { }
                        column(HasDone; "Has Done") { }
                        column(Flag; Flag) { }
                    }
                }
            }
        }
    }
}

query 87472 "QTF C4 Default TF Count"
{
    QueryType = Normal;
    OrderBy = ascending(InvoiceNo), ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(Invoice; "QTF Header")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(InvoiceType; Type) { }
            column(InvoiceNo; "No.") { }
            dataitem(InvoiceLine; "QTF Line")
            {
                DataItemLink = Type = Invoice.Type, "Document No." = Invoice."No.";
                column(ShipmentNo; "Shipment No.") { }
                dataitem(ShipmentLine; "QTF Shipment Line")
                {
                    DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                    dataitem(OrderHeader; "QTF Header")
                    {
                        DataItemLink = "No." = ShipmentLine."Order No.";
                        DataItemTableFilter = Type = const(Order);
                        column(OrderType; Type) { }
                        column(OrderNo; "No.") { }
                        column(AllDone; "All Done") { }
                        column(LineCount; "Line Count") { }
                        column(HasDone; "Has Done") { }
                        column(Flag; Flag) { }
                        column(Orders) { Method = Count; }
                    }
                }
            }
        }
    }
}

query 87473 "QTF C4 Default NoTF Plain"
{
    QueryType = Normal;
    OrderBy = ascending(InvoiceNo), ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(Invoice; "QTF Header")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(InvoiceType; Type) { }
            column(InvoiceNo; "No.") { }
            dataitem(InvoiceLine; "QTF Line")
            {
                DataItemLink = Type = Invoice.Type, "Document No." = Invoice."No.";
                column(ShipmentNo; "Shipment No.") { }
                dataitem(ShipmentLine; "QTF Shipment Line")
                {
                    DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                    dataitem(OrderHeader; "QTF Header")
                    {
                        DataItemLink = "No." = ShipmentLine."Order No.";
                        column(OrderType; Type) { }
                        column(OrderNo; "No.") { }
                        column(AllDone; "All Done") { }
                        column(LineCount; "Line Count") { }
                        column(HasDone; "Has Done") { }
                        column(Flag; Flag) { }
                    }
                }
            }
        }
    }
}

query 87474 "QTF C4 Default NoTF Count"
{
    QueryType = Normal;
    OrderBy = ascending(InvoiceNo), ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(Invoice; "QTF Header")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(InvoiceType; Type) { }
            column(InvoiceNo; "No.") { }
            dataitem(InvoiceLine; "QTF Line")
            {
                DataItemLink = Type = Invoice.Type, "Document No." = Invoice."No.";
                column(ShipmentNo; "Shipment No.") { }
                dataitem(ShipmentLine; "QTF Shipment Line")
                {
                    DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                    dataitem(OrderHeader; "QTF Header")
                    {
                        DataItemLink = "No." = ShipmentLine."Order No.";
                        column(OrderType; Type) { }
                        column(OrderNo; "No.") { }
                        column(AllDone; "All Done") { }
                        column(LineCount; "Line Count") { }
                        column(HasDone; "Has Done") { }
                        column(Flag; Flag) { }
                        column(Orders) { Method = Count; }
                    }
                }
            }
        }
    }
}

query 87475 "QTF C4 Inner TF Plain"
{
    QueryType = Normal;
    OrderBy = ascending(InvoiceNo), ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(Invoice; "QTF Header")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(InvoiceType; Type) { }
            column(InvoiceNo; "No.") { }
            dataitem(InvoiceLine; "QTF Line")
            {
                DataItemLink = Type = Invoice.Type, "Document No." = Invoice."No.";
                SqlJoinType = InnerJoin;
                column(ShipmentNo; "Shipment No.") { }
                dataitem(ShipmentLine; "QTF Shipment Line")
                {
                    DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                    SqlJoinType = InnerJoin;
                    dataitem(OrderHeader; "QTF Header")
                    {
                        DataItemLink = "No." = ShipmentLine."Order No.";
                        SqlJoinType = InnerJoin;
                        DataItemTableFilter = Type = const(Order);
                        column(OrderType; Type) { }
                        column(OrderNo; "No.") { }
                        column(AllDone; "All Done") { }
                        column(LineCount; "Line Count") { }
                        column(HasDone; "Has Done") { }
                        column(Flag; Flag) { }
                    }
                }
            }
        }
    }
}

query 87476 "QTF C4 Inner TF Count"
{
    QueryType = Normal;
    OrderBy = ascending(InvoiceNo), ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(Invoice; "QTF Header")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(InvoiceType; Type) { }
            column(InvoiceNo; "No.") { }
            dataitem(InvoiceLine; "QTF Line")
            {
                DataItemLink = Type = Invoice.Type, "Document No." = Invoice."No.";
                SqlJoinType = InnerJoin;
                column(ShipmentNo; "Shipment No.") { }
                dataitem(ShipmentLine; "QTF Shipment Line")
                {
                    DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                    SqlJoinType = InnerJoin;
                    dataitem(OrderHeader; "QTF Header")
                    {
                        DataItemLink = "No." = ShipmentLine."Order No.";
                        SqlJoinType = InnerJoin;
                        DataItemTableFilter = Type = const(Order);
                        column(OrderType; Type) { }
                        column(OrderNo; "No.") { }
                        column(AllDone; "All Done") { }
                        column(LineCount; "Line Count") { }
                        column(HasDone; "Has Done") { }
                        column(Flag; Flag) { }
                        column(Orders) { Method = Count; }
                    }
                }
            }
        }
    }
}

query 87477 "QTF C4 Inner NoTF Plain"
{
    QueryType = Normal;
    OrderBy = ascending(InvoiceNo), ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(Invoice; "QTF Header")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(InvoiceType; Type) { }
            column(InvoiceNo; "No.") { }
            dataitem(InvoiceLine; "QTF Line")
            {
                DataItemLink = Type = Invoice.Type, "Document No." = Invoice."No.";
                SqlJoinType = InnerJoin;
                column(ShipmentNo; "Shipment No.") { }
                dataitem(ShipmentLine; "QTF Shipment Line")
                {
                    DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                    SqlJoinType = InnerJoin;
                    dataitem(OrderHeader; "QTF Header")
                    {
                        DataItemLink = "No." = ShipmentLine."Order No.";
                        SqlJoinType = InnerJoin;
                        column(OrderType; Type) { }
                        column(OrderNo; "No.") { }
                        column(AllDone; "All Done") { }
                        column(LineCount; "Line Count") { }
                        column(HasDone; "Has Done") { }
                        column(Flag; Flag) { }
                    }
                }
            }
        }
    }
}

query 87478 "QTF C4 Inner NoTF Count"
{
    QueryType = Normal;
    OrderBy = ascending(InvoiceNo), ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(Invoice; "QTF Header")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(InvoiceType; Type) { }
            column(InvoiceNo; "No.") { }
            dataitem(InvoiceLine; "QTF Line")
            {
                DataItemLink = Type = Invoice.Type, "Document No." = Invoice."No.";
                SqlJoinType = InnerJoin;
                column(ShipmentNo; "Shipment No.") { }
                dataitem(ShipmentLine; "QTF Shipment Line")
                {
                    DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                    SqlJoinType = InnerJoin;
                    dataitem(OrderHeader; "QTF Header")
                    {
                        DataItemLink = "No." = ShipmentLine."Order No.";
                        SqlJoinType = InnerJoin;
                        column(OrderType; Type) { }
                        column(OrderNo; "No.") { }
                        column(AllDone; "All Done") { }
                        column(LineCount; "Line Count") { }
                        column(HasDone; "Has Done") { }
                        column(Flag; Flag) { }
                        column(Orders) { Method = Count; }
                    }
                }
            }
        }
    }
}

query 87479 "QTF C2 Default TF Plain"
{
    QueryType = Normal;
    OrderBy = ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(ShipmentLine; "QTF Shipment Line")
        {
            column(ShipmentNo; "No.") { }
            dataitem(OrderHeader; "QTF Header")
            {
                DataItemLink = "No." = ShipmentLine."Order No.";
                DataItemTableFilter = Type = const(Order);
                column(OrderType; Type) { }
                column(OrderNo; "No.") { }
                column(AllDone; "All Done") { }
                column(LineCount; "Line Count") { }
                column(HasDone; "Has Done") { }
                column(Flag; Flag) { }
            }
        }
    }
}

query 87480 "QTF C2 Default TF Count"
{
    QueryType = Normal;
    OrderBy = ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(ShipmentLine; "QTF Shipment Line")
        {
            column(ShipmentNo; "No.") { }
            dataitem(OrderHeader; "QTF Header")
            {
                DataItemLink = "No." = ShipmentLine."Order No.";
                DataItemTableFilter = Type = const(Order);
                column(OrderType; Type) { }
                column(OrderNo; "No.") { }
                column(AllDone; "All Done") { }
                column(LineCount; "Line Count") { }
                column(HasDone; "Has Done") { }
                column(Flag; Flag) { }
                column(Orders) { Method = Count; }
            }
        }
    }
}

query 87481 "QTF C2 Default NoTF Plain"
{
    QueryType = Normal;
    OrderBy = ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(ShipmentLine; "QTF Shipment Line")
        {
            column(ShipmentNo; "No.") { }
            dataitem(OrderHeader; "QTF Header")
            {
                DataItemLink = "No." = ShipmentLine."Order No.";
                column(OrderType; Type) { }
                column(OrderNo; "No.") { }
                column(AllDone; "All Done") { }
                column(LineCount; "Line Count") { }
                column(HasDone; "Has Done") { }
                column(Flag; Flag) { }
            }
        }
    }
}

query 87482 "QTF C2 Default NoTF Count"
{
    QueryType = Normal;
    OrderBy = ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(ShipmentLine; "QTF Shipment Line")
        {
            column(ShipmentNo; "No.") { }
            dataitem(OrderHeader; "QTF Header")
            {
                DataItemLink = "No." = ShipmentLine."Order No.";
                column(OrderType; Type) { }
                column(OrderNo; "No.") { }
                column(AllDone; "All Done") { }
                column(LineCount; "Line Count") { }
                column(HasDone; "Has Done") { }
                column(Flag; Flag) { }
                column(Orders) { Method = Count; }
            }
        }
    }
}

query 87483 "QTF C2 Inner TF Plain"
{
    QueryType = Normal;
    OrderBy = ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(ShipmentLine; "QTF Shipment Line")
        {
            column(ShipmentNo; "No.") { }
            dataitem(OrderHeader; "QTF Header")
            {
                DataItemLink = "No." = ShipmentLine."Order No.";
                SqlJoinType = InnerJoin;
                DataItemTableFilter = Type = const(Order);
                column(OrderType; Type) { }
                column(OrderNo; "No.") { }
                column(AllDone; "All Done") { }
                column(LineCount; "Line Count") { }
                column(HasDone; "Has Done") { }
                column(Flag; Flag) { }
            }
        }
    }
}

query 87484 "QTF C2 Inner TF Count"
{
    QueryType = Normal;
    OrderBy = ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(ShipmentLine; "QTF Shipment Line")
        {
            column(ShipmentNo; "No.") { }
            dataitem(OrderHeader; "QTF Header")
            {
                DataItemLink = "No." = ShipmentLine."Order No.";
                SqlJoinType = InnerJoin;
                DataItemTableFilter = Type = const(Order);
                column(OrderType; Type) { }
                column(OrderNo; "No.") { }
                column(AllDone; "All Done") { }
                column(LineCount; "Line Count") { }
                column(HasDone; "Has Done") { }
                column(Flag; Flag) { }
                column(Orders) { Method = Count; }
            }
        }
    }
}

query 87485 "QTF C2 Inner NoTF Plain"
{
    QueryType = Normal;
    OrderBy = ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(ShipmentLine; "QTF Shipment Line")
        {
            column(ShipmentNo; "No.") { }
            dataitem(OrderHeader; "QTF Header")
            {
                DataItemLink = "No." = ShipmentLine."Order No.";
                SqlJoinType = InnerJoin;
                column(OrderType; Type) { }
                column(OrderNo; "No.") { }
                column(AllDone; "All Done") { }
                column(LineCount; "Line Count") { }
                column(HasDone; "Has Done") { }
                column(Flag; Flag) { }
            }
        }
    }
}

query 87486 "QTF C2 Inner NoTF Count"
{
    QueryType = Normal;
    OrderBy = ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(ShipmentLine; "QTF Shipment Line")
        {
            column(ShipmentNo; "No.") { }
            dataitem(OrderHeader; "QTF Header")
            {
                DataItemLink = "No." = ShipmentLine."Order No.";
                SqlJoinType = InnerJoin;
                column(OrderType; Type) { }
                column(OrderNo; "No.") { }
                column(AllDone; "All Done") { }
                column(LineCount; "Line Count") { }
                column(HasDone; "Has Done") { }
                column(Flag; Flag) { }
                column(Orders) { Method = Count; }
            }
        }
    }
}

query 87487 "QTF C4 LeftOuter TF Count"
{
    QueryType = Normal;
    OrderBy = ascending(InvoiceNo), ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(Invoice; "QTF Header")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(InvoiceType; Type) { }
            column(InvoiceNo; "No.") { }
            dataitem(InvoiceLine; "QTF Line")
            {
                DataItemLink = Type = Invoice.Type, "Document No." = Invoice."No.";
                SqlJoinType = LeftOuterJoin;
                column(ShipmentNo; "Shipment No.") { }
                dataitem(ShipmentLine; "QTF Shipment Line")
                {
                    DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                    SqlJoinType = LeftOuterJoin;
                    dataitem(OrderHeader; "QTF Header")
                    {
                        DataItemLink = "No." = ShipmentLine."Order No.";
                        SqlJoinType = LeftOuterJoin;
                        DataItemTableFilter = Type = const(Order);
                        column(OrderType; Type) { }
                        column(OrderNo; "No.") { }
                        column(AllDone; "All Done") { }
                        column(LineCount; "Line Count") { }
                        column(HasDone; "Has Done") { }
                        column(Flag; Flag) { }
                        column(Orders) { Method = Count; }
                    }
                }
            }
        }
    }
}

query 87488 "QTF C4 LeftOuter NoTF Count"
{
    QueryType = Normal;
    OrderBy = ascending(InvoiceNo), ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(Invoice; "QTF Header")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(InvoiceType; Type) { }
            column(InvoiceNo; "No.") { }
            dataitem(InvoiceLine; "QTF Line")
            {
                DataItemLink = Type = Invoice.Type, "Document No." = Invoice."No.";
                SqlJoinType = LeftOuterJoin;
                column(ShipmentNo; "Shipment No.") { }
                dataitem(ShipmentLine; "QTF Shipment Line")
                {
                    DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                    SqlJoinType = LeftOuterJoin;
                    dataitem(OrderHeader; "QTF Header")
                    {
                        DataItemLink = "No." = ShipmentLine."Order No.";
                        SqlJoinType = LeftOuterJoin;
                        column(OrderType; Type) { }
                        column(OrderNo; "No.") { }
                        column(AllDone; "All Done") { }
                        column(LineCount; "Line Count") { }
                        column(HasDone; "Has Done") { }
                        column(Flag; Flag) { }
                        column(Orders) { Method = Count; }
                    }
                }
            }
        }
    }
}

query 87489 "QTF C3 Default TF Plain"
{
    QueryType = Normal;
    OrderBy = ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(InvoiceLine; "QTF Line")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(ShipmentNo; "Shipment No.") { }
            dataitem(ShipmentLine; "QTF Shipment Line")
            {
                DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                dataitem(OrderHeader; "QTF Header")
                {
                    DataItemLink = "No." = ShipmentLine."Order No.";
                    DataItemTableFilter = Type = const(Order);
                    column(OrderType; Type) { }
                    column(OrderNo; "No.") { }
                    column(AllDone; "All Done") { }
                    column(LineCount; "Line Count") { }
                    column(HasDone; "Has Done") { }
                    column(Flag; Flag) { }
                }
            }
        }
    }
}

query 87490 "QTF C3 Default TF Count"
{
    QueryType = Normal;
    OrderBy = ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(InvoiceLine; "QTF Line")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(ShipmentNo; "Shipment No.") { }
            dataitem(ShipmentLine; "QTF Shipment Line")
            {
                DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                dataitem(OrderHeader; "QTF Header")
                {
                    DataItemLink = "No." = ShipmentLine."Order No.";
                    DataItemTableFilter = Type = const(Order);
                    column(OrderType; Type) { }
                    column(OrderNo; "No.") { }
                    column(AllDone; "All Done") { }
                    column(LineCount; "Line Count") { }
                    column(HasDone; "Has Done") { }
                    column(Flag; Flag) { }
                    column(Orders) { Method = Count; }
                }
            }
        }
    }
}

query 87491 "QTF C3 Default NoTF Plain"
{
    QueryType = Normal;
    OrderBy = ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(InvoiceLine; "QTF Line")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(ShipmentNo; "Shipment No.") { }
            dataitem(ShipmentLine; "QTF Shipment Line")
            {
                DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                dataitem(OrderHeader; "QTF Header")
                {
                    DataItemLink = "No." = ShipmentLine."Order No.";
                    column(OrderType; Type) { }
                    column(OrderNo; "No.") { }
                    column(AllDone; "All Done") { }
                    column(LineCount; "Line Count") { }
                    column(HasDone; "Has Done") { }
                    column(Flag; Flag) { }
                }
            }
        }
    }
}

query 87492 "QTF C3 Default NoTF Count"
{
    QueryType = Normal;
    OrderBy = ascending(ShipmentNo), ascending(OrderType), ascending(OrderNo);

    elements
    {
        dataitem(InvoiceLine; "QTF Line")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(ShipmentNo; "Shipment No.") { }
            dataitem(ShipmentLine; "QTF Shipment Line")
            {
                DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                dataitem(OrderHeader; "QTF Header")
                {
                    DataItemLink = "No." = ShipmentLine."Order No.";
                    column(OrderType; Type) { }
                    column(OrderNo; "No.") { }
                    column(AllDone; "All Done") { }
                    column(LineCount; "Line Count") { }
                    column(HasDone; "Has Done") { }
                    column(Flag; Flag) { }
                    column(Orders) { Method = Count; }
                }
            }
        }
    }
}

query 87493 "QTF No OrderBy"
{
    QueryType = Normal;

    elements
    {
        dataitem(Invoice; "QTF Header")
        {
            DataItemTableFilter = Type = const(Invoice);
            column(InvoiceType; Type) { }
            column(InvoiceNo; "No.") { }
            dataitem(InvoiceLine; "QTF Line")
            {
                DataItemLink = Type = Invoice.Type, "Document No." = Invoice."No.";
                column(ShipmentNo; "Shipment No.") { }
                dataitem(ShipmentLine; "QTF Shipment Line")
                {
                    DataItemLink = "No." = InvoiceLine."Shipment No.", "Line No." = InvoiceLine."Shipment Line No.";
                    dataitem(OrderHeader; "QTF Header")
                    {
                        DataItemLink = "No." = ShipmentLine."Order No.";
                        DataItemTableFilter = Type = const(Order);
                        column(OrderType; Type) { }
                        column(OrderNo; "No.") { }
                        column(AllDone; "All Done") { }
                        column(LineCount; "Line Count") { }
                        column(HasDone; "Has Done") { }
                        column(Flag; Flag) { }
                        column(Orders) { Method = Count; }
                    }
                }
            }
        }
    }
}

codeunit 87194 "QTF Seed"
{
    procedure Seed()
    var
        Header: Record "QTF Header";
        Line: Record "QTF Line";
        ShipmentLine: Record "QTF Shipment Line";
    begin
        Header.DeleteAll();
        Line.DeleteAll();
        ShipmentLine.DeleteAll();
        AddHeader(Header.Type::Invoice, 'I1', false);
        AddHeader(Header.Type::Invoice, 'I2', false);
        AddHeader(Header.Type::Invoice, 'I3', false);
        AddHeader(Header.Type::Invoice, 'S1', false);
        AddHeader(Header.Type::Order, 'O1', true);
        AddHeader(Header.Type::Order, 'O2', true);
        AddHeader(Header.Type::Order, 'O3', false);
        AddHeader(Header.Type::Order, 'O4', true);
        AddHeader(Header.Type::Order, 'S1', true);
        AddLine(Header.Type::Invoice, 'I1', 1, 'SH1', 1, false, 1);
        AddLine(Header.Type::Invoice, 'I1', 2, 'SH1', 2, false, 1);
        AddLine(Header.Type::Invoice, 'I1', 3, 'SH2', 1, false, 1);
        AddLine(Header.Type::Invoice, 'I1', 4, '', 0, false, 1);
        AddLine(Header.Type::Invoice, 'I2', 1, 'SH3', 1, false, 1);
        AddLine(Header.Type::Invoice, 'I2', 2, 'SH9', 1, false, 1);
        AddLine(Header.Type::Invoice, 'S1', 1, 'SH4', 1, false, 1);
        AddLine(Header.Type::Invoice, 'S1', 2, 'SH5', 1, false, 1);
        AddLine(Header.Type::Order, 'O1', 1, '', 0, true, 1);
        AddLine(Header.Type::Order, 'O1', 2, '', 0, false, 1);
        AddLine(Header.Type::Order, 'O2', 1, '', 0, true, 1);
        AddLine(Header.Type::Order, 'O4', 1, '', 0, true, 0);
        AddLine(Header.Type::Order, 'S1', 1, '', 0, true, 1);
        AddShipmentLine('SH1', 1, 'O1');
        AddShipmentLine('SH1', 2, 'O1');
        AddShipmentLine('SH2', 1, 'O2');
        AddShipmentLine('SH3', 1, 'O3');
        AddShipmentLine('SH4', 1, 'S1');
        AddShipmentLine('SH5', 1, 'O4');
        AddShipmentLine('SH6', 1, 'O9');
        AddShipmentLine('SH7', 1, 'O2');
    end;

    local procedure AddHeader(Type: Option; No: Code[10]; Flag: Boolean)
    var
        Header: Record "QTF Header";
    begin
        Header.Type := Type;
        Header."No." := No;
        Header.Flag := Flag;
        Header.Insert();
    end;

    local procedure AddLine(Type: Option; No: Code[10]; LineNo: Integer; ShipmentNo: Code[10]; ShipmentLineNo: Integer; Done: Boolean; Kind: Integer)
    var
        Line: Record "QTF Line";
    begin
        Line.Type := Type;
        Line."Document No." := No;
        Line."Line No." := LineNo;
        Line."Shipment No." := ShipmentNo;
        Line."Shipment Line No." := ShipmentLineNo;
        Line.Done := Done;
        Line.Kind := Kind;
        Line.Insert();
    end;

    local procedure AddShipmentLine(No: Code[10]; LineNo: Integer; OrderNo: Code[10])
    var
        ShipmentLine: Record "QTF Shipment Line";
    begin
        ShipmentLine."No." := No;
        ShipmentLine."Line No." := LineNo;
        ShipmentLine."Order No." := OrderNo;
        ShipmentLine.Insert();
    end;

    procedure RowText(OrderType: Integer; OrderNo: Text; AllDone: Boolean; LineCount: Integer; HasDone: Boolean; Flag: Boolean): Text
    begin
        exit(StrSubstNo('>%1:%2[%3,%4,%5,%6]', OrderType, OrderNo, Format(AllDone, 0, 9), LineCount, Format(HasDone, 0, 9), Format(Flag, 0, 9)));
    end;
}

codeunit 87195 "QTF Table Filter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Seed: Codeunit "QTF Seed";

    [Test]
    procedure Query_Chain4_Default_TableFilter_Plain_NoFilter_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; no filter: I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] I2/SH3>1:O3[false,0,false,false] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] I2/SH3>1:O3[false,0,false,false] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_TableFilter_Plain_AllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I2/SH3>1:O3[false,0,false,false] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I2/SH3>1:O3[false,0,false,false] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_TableFilter_Plain_AllDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, true): I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] 
    var
        Rows: Query "QTF C4 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_TableFilter_Plain_LineCountZero_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(LineCount, 0): I2/SH3>1:O3[false,0,false,false] 
    var
        Rows: Query "QTF C4 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I2/SH3>1:O3[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_TableFilter_Plain_HasDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(HasDone, true): I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_TableFilter_Plain_FlagTrueAllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_TableFilter_Count_NoFilter_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; no filter: I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 I2/SH3>1:O3[false,0,false,false]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 I2/SH3>1:O3[false,0,false,false]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_TableFilter_Count_AllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true]*2 I2/SH3>1:O3[false,0,false,false]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I2/SH3>1:O3[false,0,false,false]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_TableFilter_Count_AllDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, true): I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 
    var
        Rows: Query "QTF C4 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_TableFilter_Count_LineCountZero_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(LineCount, 0): I2/SH3>1:O3[false,0,false,false]*1 
    var
        Rows: Query "QTF C4 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I2/SH3>1:O3[false,0,false,false]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_TableFilter_Count_HasDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(HasDone, true): I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_TableFilter_Count_FlagTrueAllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true]*2 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_NoTableFilter_Plain_NoFilter_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; no filter: I1/>0:[false,0,false,false] I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] I2/SH3>1:O3[false,0,false,false] I2/SH9>0:[false,0,false,false] I3/>0:[false,0,false,false] S1/SH4>0:S1[false,2,false,false] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/>0:[false,0,false,false] I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] I2/SH3>1:O3[false,0,false,false] I2/SH9>0:[false,0,false,false] I3/>0:[false,0,false,false] S1/SH4>0:S1[false,2,false,false] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_NoTableFilter_Plain_AllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, false): I1/>0:[false,0,false,false] I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I2/SH3>1:O3[false,0,false,false] I2/SH9>0:[false,0,false,false] I3/>0:[false,0,false,false] S1/SH4>0:S1[false,2,false,false] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/>0:[false,0,false,false] I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I2/SH3>1:O3[false,0,false,false] I2/SH9>0:[false,0,false,false] I3/>0:[false,0,false,false] S1/SH4>0:S1[false,2,false,false] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_NoTableFilter_Plain_AllDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, true): I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] 
    var
        Rows: Query "QTF C4 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_NoTableFilter_Plain_LineCountZero_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(LineCount, 0): I1/>0:[false,0,false,false] I2/SH3>1:O3[false,0,false,false] I2/SH9>0:[false,0,false,false] I3/>0:[false,0,false,false] 
    var
        Rows: Query "QTF C4 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/>0:[false,0,false,false] I2/SH3>1:O3[false,0,false,false] I2/SH9>0:[false,0,false,false] I3/>0:[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_NoTableFilter_Plain_HasDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(HasDone, true): I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_NoTableFilter_Plain_FlagTrueAllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_NoTableFilter_Count_NoFilter_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; no filter: I1/>0:[false,0,false,false]*0 I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 I2/SH3>1:O3[false,0,false,false]*1 I2/SH9>0:[false,0,false,false]*0 I3/>0:[false,0,false,false]*0 S1/SH4>0:S1[false,2,false,false]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/>0:[false,0,false,false]*0 I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 I2/SH3>1:O3[false,0,false,false]*1 I2/SH9>0:[false,0,false,false]*0 I3/>0:[false,0,false,false]*0 S1/SH4>0:S1[false,2,false,false]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_NoTableFilter_Count_AllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, false): I1/>0:[false,0,false,false]*0 I1/SH1>1:O1[false,2,true,true]*2 I2/SH3>1:O3[false,0,false,false]*1 I2/SH9>0:[false,0,false,false]*0 I3/>0:[false,0,false,false]*0 S1/SH4>0:S1[false,2,false,false]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/>0:[false,0,false,false]*0 I1/SH1>1:O1[false,2,true,true]*2 I2/SH3>1:O3[false,0,false,false]*1 I2/SH9>0:[false,0,false,false]*0 I3/>0:[false,0,false,false]*0 S1/SH4>0:S1[false,2,false,false]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_NoTableFilter_Count_AllDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, true): I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 
    var
        Rows: Query "QTF C4 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_NoTableFilter_Count_LineCountZero_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(LineCount, 0): I1/>0:[false,0,false,false]*0 I2/SH3>1:O3[false,0,false,false]*1 I2/SH9>0:[false,0,false,false]*0 I3/>0:[false,0,false,false]*0 
    var
        Rows: Query "QTF C4 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/>0:[false,0,false,false]*0 I2/SH3>1:O3[false,0,false,false]*1 I2/SH9>0:[false,0,false,false]*0 I3/>0:[false,0,false,false]*0 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_NoTableFilter_Count_HasDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(HasDone, true): I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Default_NoTableFilter_Count_FlagTrueAllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true]*2 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_TableFilter_Plain_NoFilter_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, without Method = Count; no filter: I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] I2/SH3>1:O3[false,0,false,false] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Inner TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] I2/SH3>1:O3[false,0,false,false] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_TableFilter_Plain_AllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I2/SH3>1:O3[false,0,false,false] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Inner TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I2/SH3>1:O3[false,0,false,false] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_TableFilter_Plain_AllDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, true): I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] 
    var
        Rows: Query "QTF C4 Inner TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_TableFilter_Plain_LineCountZero_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, without Method = Count; SetRange(LineCount, 0): I2/SH3>1:O3[false,0,false,false] 
    var
        Rows: Query "QTF C4 Inner TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I2/SH3>1:O3[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_TableFilter_Plain_HasDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, without Method = Count; SetRange(HasDone, true): I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Inner TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_TableFilter_Plain_FlagTrueAllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, without Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Inner TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_TableFilter_Count_NoFilter_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, with Method = Count; no filter: I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 I2/SH3>1:O3[false,0,false,false]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Inner TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 I2/SH3>1:O3[false,0,false,false]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_TableFilter_Count_AllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true]*2 I2/SH3>1:O3[false,0,false,false]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Inner TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I2/SH3>1:O3[false,0,false,false]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_TableFilter_Count_AllDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, true): I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 
    var
        Rows: Query "QTF C4 Inner TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_TableFilter_Count_LineCountZero_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(LineCount, 0): I2/SH3>1:O3[false,0,false,false]*1 
    var
        Rows: Query "QTF C4 Inner TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I2/SH3>1:O3[false,0,false,false]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_TableFilter_Count_HasDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(HasDone, true): I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Inner TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_TableFilter_Count_FlagTrueAllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true]*2 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Inner TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_NoTableFilter_Plain_NoFilter_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, without Method = Count; no filter: I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] I2/SH3>1:O3[false,0,false,false] S1/SH4>0:S1[false,2,false,false] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Inner NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] I2/SH3>1:O3[false,0,false,false] S1/SH4>0:S1[false,2,false,false] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_NoTableFilter_Plain_AllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I2/SH3>1:O3[false,0,false,false] S1/SH4>0:S1[false,2,false,false] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Inner NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I2/SH3>1:O3[false,0,false,false] S1/SH4>0:S1[false,2,false,false] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_NoTableFilter_Plain_AllDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, true): I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] 
    var
        Rows: Query "QTF C4 Inner NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_NoTableFilter_Plain_LineCountZero_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, without Method = Count; SetRange(LineCount, 0): I2/SH3>1:O3[false,0,false,false] 
    var
        Rows: Query "QTF C4 Inner NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I2/SH3>1:O3[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_NoTableFilter_Plain_HasDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, without Method = Count; SetRange(HasDone, true): I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Inner NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] I1/SH2>1:O2[true,1,true,true] S1/SH4>1:S1[true,1,true,true] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_NoTableFilter_Plain_FlagTrueAllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, without Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] S1/SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C4 Inner NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true] I1/SH1>1:O1[false,2,true,true] S1/SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_NoTableFilter_Count_NoFilter_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, with Method = Count; no filter: I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 I2/SH3>1:O3[false,0,false,false]*1 S1/SH4>0:S1[false,2,false,false]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Inner NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 I2/SH3>1:O3[false,0,false,false]*1 S1/SH4>0:S1[false,2,false,false]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_NoTableFilter_Count_AllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true]*2 I2/SH3>1:O3[false,0,false,false]*1 S1/SH4>0:S1[false,2,false,false]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Inner NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I2/SH3>1:O3[false,0,false,false]*1 S1/SH4>0:S1[false,2,false,false]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_NoTableFilter_Count_AllDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, true): I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 
    var
        Rows: Query "QTF C4 Inner NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_NoTableFilter_Count_LineCountZero_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(LineCount, 0): I2/SH3>1:O3[false,0,false,false]*1 
    var
        Rows: Query "QTF C4 Inner NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I2/SH3>1:O3[false,0,false,false]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_NoTableFilter_Count_HasDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(HasDone, true): I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Inner NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_Inner_NoTableFilter_Count_FlagTrueAllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true]*2 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 Inner NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_TableFilter_Plain_NoFilter_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; no filter: SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH3>1:O3[false,0,false,false] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] 
    var
        Rows: Query "QTF C2 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH3>1:O3[false,0,false,false] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_TableFilter_Plain_AllDoneFalse_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, false): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH3>1:O3[false,0,false,false] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C2 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH3>1:O3[false,0,false,false] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_TableFilter_Plain_AllDoneTrue_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, true): SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH7>1:O2[true,1,true,true] 
    var
        Rows: Query "QTF C2 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH7>1:O2[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_TableFilter_Plain_LineCountZero_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(LineCount, 0): SH3>1:O3[false,0,false,false] 
    var
        Rows: Query "QTF C2 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH3>1:O3[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_TableFilter_Plain_HasDoneTrue_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(HasDone, true): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] 
    var
        Rows: Query "QTF C2 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_TableFilter_Plain_FlagTrueAllDoneFalse_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C2 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_TableFilter_Count_NoFilter_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; no filter: SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH3>1:O3[false,0,false,false]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 
    var
        Rows: Query "QTF C2 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH3>1:O3[false,0,false,false]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_TableFilter_Count_AllDoneFalse_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, false): SH1>1:O1[false,2,true,true]*2 SH3>1:O3[false,0,false,false]*1 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C2 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH3>1:O3[false,0,false,false]*1 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_TableFilter_Count_AllDoneTrue_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, true): SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 
    var
        Rows: Query "QTF C2 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_TableFilter_Count_LineCountZero_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(LineCount, 0): SH3>1:O3[false,0,false,false]*1 
    var
        Rows: Query "QTF C2 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH3>1:O3[false,0,false,false]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_TableFilter_Count_HasDoneTrue_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(HasDone, true): SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 
    var
        Rows: Query "QTF C2 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_TableFilter_Count_FlagTrueAllDoneFalse_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): SH1>1:O1[false,2,true,true]*2 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C2 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_NoTableFilter_Plain_NoFilter_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; no filter: SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH3>1:O3[false,0,false,false] SH4>0:S1[false,2,false,false] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH6>0:[false,0,false,false] SH7>1:O2[true,1,true,true] 
    var
        Rows: Query "QTF C2 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH3>1:O3[false,0,false,false] SH4>0:S1[false,2,false,false] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH6>0:[false,0,false,false] SH7>1:O2[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_NoTableFilter_Plain_AllDoneFalse_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, false): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH3>1:O3[false,0,false,false] SH4>0:S1[false,2,false,false] SH5>1:O4[false,1,true,true] SH6>0:[false,0,false,false] 
    var
        Rows: Query "QTF C2 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH3>1:O3[false,0,false,false] SH4>0:S1[false,2,false,false] SH5>1:O4[false,1,true,true] SH6>0:[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_NoTableFilter_Plain_AllDoneTrue_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, true): SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH7>1:O2[true,1,true,true] 
    var
        Rows: Query "QTF C2 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH7>1:O2[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_NoTableFilter_Plain_LineCountZero_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(LineCount, 0): SH3>1:O3[false,0,false,false] SH6>0:[false,0,false,false] 
    var
        Rows: Query "QTF C2 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH3>1:O3[false,0,false,false] SH6>0:[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_NoTableFilter_Plain_HasDoneTrue_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(HasDone, true): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] 
    var
        Rows: Query "QTF C2 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_NoTableFilter_Plain_FlagTrueAllDoneFalse_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C2 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_NoTableFilter_Count_NoFilter_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; no filter: SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH3>1:O3[false,0,false,false]*1 SH4>0:S1[false,2,false,false]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH6>0:[false,0,false,false]*0 SH7>1:O2[true,1,true,true]*1 
    var
        Rows: Query "QTF C2 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH3>1:O3[false,0,false,false]*1 SH4>0:S1[false,2,false,false]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH6>0:[false,0,false,false]*0 SH7>1:O2[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_NoTableFilter_Count_AllDoneFalse_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, false): SH1>1:O1[false,2,true,true]*2 SH3>1:O3[false,0,false,false]*1 SH4>0:S1[false,2,false,false]*1 SH5>1:O4[false,1,true,true]*1 SH6>0:[false,0,false,false]*0 
    var
        Rows: Query "QTF C2 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH3>1:O3[false,0,false,false]*1 SH4>0:S1[false,2,false,false]*1 SH5>1:O4[false,1,true,true]*1 SH6>0:[false,0,false,false]*0 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_NoTableFilter_Count_AllDoneTrue_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, true): SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 
    var
        Rows: Query "QTF C2 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_NoTableFilter_Count_LineCountZero_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(LineCount, 0): SH3>1:O3[false,0,false,false]*1 SH6>0:[false,0,false,false]*0 
    var
        Rows: Query "QTF C2 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH3>1:O3[false,0,false,false]*1 SH6>0:[false,0,false,false]*0 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_NoTableFilter_Count_HasDoneTrue_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(HasDone, true): SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 
    var
        Rows: Query "QTF C2 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Default_NoTableFilter_Count_FlagTrueAllDoneFalse_Rows()
    // CLAIM: shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): SH1>1:O1[false,2,true,true]*2 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C2 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_TableFilter_Plain_NoFilter_Rows()
    // CLAIM: shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, without Method = Count; no filter: SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH3>1:O3[false,0,false,false] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] 
    var
        Rows: Query "QTF C2 Inner TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH3>1:O3[false,0,false,false] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_TableFilter_Plain_AllDoneFalse_Rows()
    // CLAIM: shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, false): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH3>1:O3[false,0,false,false] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C2 Inner TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH3>1:O3[false,0,false,false] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_TableFilter_Plain_AllDoneTrue_Rows()
    // CLAIM: shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, true): SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH7>1:O2[true,1,true,true] 
    var
        Rows: Query "QTF C2 Inner TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH7>1:O2[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_TableFilter_Plain_LineCountZero_Rows()
    // CLAIM: shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, without Method = Count; SetRange(LineCount, 0): SH3>1:O3[false,0,false,false] 
    var
        Rows: Query "QTF C2 Inner TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH3>1:O3[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_TableFilter_Plain_HasDoneTrue_Rows()
    // CLAIM: shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, without Method = Count; SetRange(HasDone, true): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] 
    var
        Rows: Query "QTF C2 Inner TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_TableFilter_Plain_FlagTrueAllDoneFalse_Rows()
    // CLAIM: shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, without Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C2 Inner TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_TableFilter_Count_NoFilter_Rows()
    // CLAIM: shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, with Method = Count; no filter: SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH3>1:O3[false,0,false,false]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 
    var
        Rows: Query "QTF C2 Inner TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH3>1:O3[false,0,false,false]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_TableFilter_Count_AllDoneFalse_Rows()
    // CLAIM: shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, false): SH1>1:O1[false,2,true,true]*2 SH3>1:O3[false,0,false,false]*1 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C2 Inner TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH3>1:O3[false,0,false,false]*1 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_TableFilter_Count_AllDoneTrue_Rows()
    // CLAIM: shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, true): SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 
    var
        Rows: Query "QTF C2 Inner TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_TableFilter_Count_LineCountZero_Rows()
    // CLAIM: shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(LineCount, 0): SH3>1:O3[false,0,false,false]*1 
    var
        Rows: Query "QTF C2 Inner TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH3>1:O3[false,0,false,false]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_TableFilter_Count_HasDoneTrue_Rows()
    // CLAIM: shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(HasDone, true): SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 
    var
        Rows: Query "QTF C2 Inner TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_TableFilter_Count_FlagTrueAllDoneFalse_Rows()
    // CLAIM: shipment line > order header, InnerJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): SH1>1:O1[false,2,true,true]*2 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C2 Inner TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_NoTableFilter_Plain_NoFilter_Rows()
    // CLAIM: shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, without Method = Count; no filter: SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH3>1:O3[false,0,false,false] SH4>0:S1[false,2,false,false] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] 
    var
        Rows: Query "QTF C2 Inner NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH3>1:O3[false,0,false,false] SH4>0:S1[false,2,false,false] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_NoTableFilter_Plain_AllDoneFalse_Rows()
    // CLAIM: shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, false): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH3>1:O3[false,0,false,false] SH4>0:S1[false,2,false,false] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C2 Inner NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH3>1:O3[false,0,false,false] SH4>0:S1[false,2,false,false] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_NoTableFilter_Plain_AllDoneTrue_Rows()
    // CLAIM: shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, true): SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH7>1:O2[true,1,true,true] 
    var
        Rows: Query "QTF C2 Inner NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH7>1:O2[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_NoTableFilter_Plain_LineCountZero_Rows()
    // CLAIM: shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, without Method = Count; SetRange(LineCount, 0): SH3>1:O3[false,0,false,false] 
    var
        Rows: Query "QTF C2 Inner NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH3>1:O3[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_NoTableFilter_Plain_HasDoneTrue_Rows()
    // CLAIM: shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, without Method = Count; SetRange(HasDone, true): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] 
    var
        Rows: Query "QTF C2 Inner NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH7>1:O2[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_NoTableFilter_Plain_FlagTrueAllDoneFalse_Rows()
    // CLAIM: shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, without Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C2 Inner NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_NoTableFilter_Count_NoFilter_Rows()
    // CLAIM: shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, with Method = Count; no filter: SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH3>1:O3[false,0,false,false]*1 SH4>0:S1[false,2,false,false]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 
    var
        Rows: Query "QTF C2 Inner NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH3>1:O3[false,0,false,false]*1 SH4>0:S1[false,2,false,false]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_NoTableFilter_Count_AllDoneFalse_Rows()
    // CLAIM: shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, false): SH1>1:O1[false,2,true,true]*2 SH3>1:O3[false,0,false,false]*1 SH4>0:S1[false,2,false,false]*1 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C2 Inner NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH3>1:O3[false,0,false,false]*1 SH4>0:S1[false,2,false,false]*1 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_NoTableFilter_Count_AllDoneTrue_Rows()
    // CLAIM: shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, true): SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 
    var
        Rows: Query "QTF C2 Inner NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_NoTableFilter_Count_LineCountZero_Rows()
    // CLAIM: shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(LineCount, 0): SH3>1:O3[false,0,false,false]*1 
    var
        Rows: Query "QTF C2 Inner NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH3>1:O3[false,0,false,false]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_NoTableFilter_Count_HasDoneTrue_Rows()
    // CLAIM: shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(HasDone, true): SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 
    var
        Rows: Query "QTF C2 Inner NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH7>1:O2[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain2_Inner_NoTableFilter_Count_FlagTrueAllDoneFalse_Rows()
    // CLAIM: shipment line > order header, InnerJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): SH1>1:O1[false,2,true,true]*2 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C2 Inner NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_LeftOuter_TableFilter_Count_NoFilter_Rows()
    // CLAIM: invoice header > line > shipment line > order header, LeftOuterJoin, with a DataItemTableFilter on the order header, with Method = Count; no filter: I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 I2/SH3>1:O3[false,0,false,false]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 LeftOuter TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 I2/SH3>1:O3[false,0,false,false]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_LeftOuter_TableFilter_Count_AllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, LeftOuterJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true]*2 I2/SH3>1:O3[false,0,false,false]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 LeftOuter TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I2/SH3>1:O3[false,0,false,false]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_LeftOuter_TableFilter_Count_AllDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, LeftOuterJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, true): I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 
    var
        Rows: Query "QTF C4 LeftOuter TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_LeftOuter_TableFilter_Count_LineCountZero_Rows()
    // CLAIM: invoice header > line > shipment line > order header, LeftOuterJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(LineCount, 0): I2/SH3>1:O3[false,0,false,false]*1 
    var
        Rows: Query "QTF C4 LeftOuter TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I2/SH3>1:O3[false,0,false,false]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_LeftOuter_TableFilter_Count_HasDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, LeftOuterJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(HasDone, true): I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 LeftOuter TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_LeftOuter_TableFilter_Count_FlagTrueAllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, LeftOuterJoin, with a DataItemTableFilter on the order header, with Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true]*2 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 LeftOuter TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_LeftOuter_NoTableFilter_Count_NoFilter_Rows()
    // CLAIM: invoice header > line > shipment line > order header, LeftOuterJoin, without a DataItemTableFilter on the order header, with Method = Count; no filter: I1/>0:[false,0,false,false]*0 I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 I2/SH3>1:O3[false,0,false,false]*1 I2/SH9>0:[false,0,false,false]*0 I3/>0:[false,0,false,false]*0 S1/SH4>0:S1[false,2,false,false]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 LeftOuter NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/>0:[false,0,false,false]*0 I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 I2/SH3>1:O3[false,0,false,false]*1 I2/SH9>0:[false,0,false,false]*0 I3/>0:[false,0,false,false]*0 S1/SH4>0:S1[false,2,false,false]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_LeftOuter_NoTableFilter_Count_AllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, LeftOuterJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, false): I1/>0:[false,0,false,false]*0 I1/SH1>1:O1[false,2,true,true]*2 I2/SH3>1:O3[false,0,false,false]*1 I2/SH9>0:[false,0,false,false]*0 I3/>0:[false,0,false,false]*0 S1/SH4>0:S1[false,2,false,false]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 LeftOuter NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/>0:[false,0,false,false]*0 I1/SH1>1:O1[false,2,true,true]*2 I2/SH3>1:O3[false,0,false,false]*1 I2/SH9>0:[false,0,false,false]*0 I3/>0:[false,0,false,false]*0 S1/SH4>0:S1[false,2,false,false]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_LeftOuter_NoTableFilter_Count_AllDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, LeftOuterJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, true): I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 
    var
        Rows: Query "QTF C4 LeftOuter NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_LeftOuter_NoTableFilter_Count_LineCountZero_Rows()
    // CLAIM: invoice header > line > shipment line > order header, LeftOuterJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(LineCount, 0): I1/>0:[false,0,false,false]*0 I2/SH3>1:O3[false,0,false,false]*1 I2/SH9>0:[false,0,false,false]*0 I3/>0:[false,0,false,false]*0 
    var
        Rows: Query "QTF C4 LeftOuter NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/>0:[false,0,false,false]*0 I2/SH3>1:O3[false,0,false,false]*1 I2/SH9>0:[false,0,false,false]*0 I3/>0:[false,0,false,false]*0 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_LeftOuter_NoTableFilter_Count_HasDoneTrue_Rows()
    // CLAIM: invoice header > line > shipment line > order header, LeftOuterJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(HasDone, true): I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 LeftOuter NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 I1/SH2>1:O2[true,1,true,true]*1 S1/SH4>1:S1[true,1,true,true]*1 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain4_LeftOuter_NoTableFilter_Count_FlagTrueAllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, LeftOuterJoin, without a DataItemTableFilter on the order header, with Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true]*2 S1/SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C4 LeftOuter NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 S1/SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_TableFilter_Plain_NoFilter_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; no filter: SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH3>1:O3[false,0,false,false] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C3 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH3>1:O3[false,0,false,false] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_TableFilter_Plain_AllDoneFalse_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, false): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH3>1:O3[false,0,false,false] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C3 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH3>1:O3[false,0,false,false] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_TableFilter_Plain_AllDoneTrue_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, true): SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] 
    var
        Rows: Query "QTF C3 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_TableFilter_Plain_LineCountZero_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(LineCount, 0): SH3>1:O3[false,0,false,false] 
    var
        Rows: Query "QTF C3 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH3>1:O3[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_TableFilter_Plain_HasDoneTrue_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(HasDone, true): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C3 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_TableFilter_Plain_FlagTrueAllDoneFalse_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, without Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C3 Default TF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_TableFilter_Count_NoFilter_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; no filter: SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH3>1:O3[false,0,false,false]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C3 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH3>1:O3[false,0,false,false]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_TableFilter_Count_AllDoneFalse_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, false): SH1>1:O1[false,2,true,true]*2 SH3>1:O3[false,0,false,false]*1 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C3 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH3>1:O3[false,0,false,false]*1 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_TableFilter_Count_AllDoneTrue_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, true): SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 
    var
        Rows: Query "QTF C3 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_TableFilter_Count_LineCountZero_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(LineCount, 0): SH3>1:O3[false,0,false,false]*1 
    var
        Rows: Query "QTF C3 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH3>1:O3[false,0,false,false]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_TableFilter_Count_HasDoneTrue_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(HasDone, true): SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C3 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_TableFilter_Count_FlagTrueAllDoneFalse_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): SH1>1:O1[false,2,true,true]*2 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C3 Default TF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_NoTableFilter_Plain_NoFilter_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; no filter: >0:[false,0,false,false] SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH3>1:O3[false,0,false,false] SH4>0:S1[false,2,false,false] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH9>0:[false,0,false,false] 
    var
        Rows: Query "QTF C3 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('>0:[false,0,false,false] SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH3>1:O3[false,0,false,false] SH4>0:S1[false,2,false,false] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] SH9>0:[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_NoTableFilter_Plain_AllDoneFalse_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, false): >0:[false,0,false,false] SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH3>1:O3[false,0,false,false] SH4>0:S1[false,2,false,false] SH5>1:O4[false,1,true,true] SH9>0:[false,0,false,false] 
    var
        Rows: Query "QTF C3 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('>0:[false,0,false,false] SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH3>1:O3[false,0,false,false] SH4>0:S1[false,2,false,false] SH5>1:O4[false,1,true,true] SH9>0:[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_NoTableFilter_Plain_AllDoneTrue_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(AllDone, true): SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] 
    var
        Rows: Query "QTF C3 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_NoTableFilter_Plain_LineCountZero_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(LineCount, 0): >0:[false,0,false,false] SH3>1:O3[false,0,false,false] SH9>0:[false,0,false,false] 
    var
        Rows: Query "QTF C3 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('>0:[false,0,false,false] SH3>1:O3[false,0,false,false] SH9>0:[false,0,false,false] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_NoTableFilter_Plain_HasDoneTrue_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(HasDone, true): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C3 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH2>1:O2[true,1,true,true] SH4>1:S1[true,1,true,true] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_NoTableFilter_Plain_FlagTrueAllDoneFalse_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, without Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH5>1:O4[false,1,true,true] 
    var
        Rows: Query "QTF C3 Default NoTF Plain";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true] SH1>1:O1[false,2,true,true] SH5>1:O4[false,1,true,true] ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_NoTableFilter_Count_NoFilter_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; no filter: >0:[false,0,false,false]*0 SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH3>1:O3[false,0,false,false]*1 SH4>0:S1[false,2,false,false]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH9>0:[false,0,false,false]*0 
    var
        Rows: Query "QTF C3 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('>0:[false,0,false,false]*0 SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH3>1:O3[false,0,false,false]*1 SH4>0:S1[false,2,false,false]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 SH9>0:[false,0,false,false]*0 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_NoTableFilter_Count_AllDoneFalse_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, false): >0:[false,0,false,false]*0 SH1>1:O1[false,2,true,true]*2 SH3>1:O3[false,0,false,false]*1 SH4>0:S1[false,2,false,false]*1 SH5>1:O4[false,1,true,true]*1 SH9>0:[false,0,false,false]*0 
    var
        Rows: Query "QTF C3 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('>0:[false,0,false,false]*0 SH1>1:O1[false,2,true,true]*2 SH3>1:O3[false,0,false,false]*1 SH4>0:S1[false,2,false,false]*1 SH5>1:O4[false,1,true,true]*1 SH9>0:[false,0,false,false]*0 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_NoTableFilter_Count_AllDoneTrue_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(AllDone, true): SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 
    var
        Rows: Query "QTF C3 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(AllDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_NoTableFilter_Count_LineCountZero_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(LineCount, 0): >0:[false,0,false,false]*0 SH3>1:O3[false,0,false,false]*1 SH9>0:[false,0,false,false]*0 
    var
        Rows: Query "QTF C3 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(LineCount, 0);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('>0:[false,0,false,false]*0 SH3>1:O3[false,0,false,false]*1 SH9>0:[false,0,false,false]*0 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_NoTableFilter_Count_HasDoneTrue_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(HasDone, true): SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C3 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(HasDone, true);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH2>1:O2[true,1,true,true]*1 SH4>1:S1[true,1,true,true]*1 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_Chain3_Default_NoTableFilter_Count_FlagTrueAllDoneFalse_Rows()
    // CLAIM: line > shipment line > order header, no SqlJoinType, without a DataItemTableFilter on the order header, with Method = Count; SetRange(Flag, true) and SetRange(AllDone, false): SH1>1:O1[false,2,true,true]*2 SH5>1:O4[false,1,true,true]*1 
    var
        Rows: Query "QTF C3 Default NoTF Count";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('SH1>1:O1[false,2,true,true]*2 SH5>1:O4[false,1,true,true]*1 ', Actual, 'the rows of the query');
    end;

    [Test]
    procedure Query_NoOrderBy_FlagTrueAllDoneFalse_Rows()
    // CLAIM: invoice header > line > shipment line > order header, no SqlJoinType, with a DataItemTableFilter on the order header, with Method = Count, no OrderBy, one invoice; SetRange(Flag, true) and SetRange(AllDone, false): I1/SH1>1:O1[false,2,true,true]*2 
    var
        Rows: Query "QTF No OrderBy";
        Actual: Text;
    begin
        Seed.Seed();
        Rows.SetRange(InvoiceType, 0);
        Rows.SetRange(InvoiceNo, 'I1');
        Rows.SetRange(Flag, true);
        Rows.SetRange(AllDone, false);
        Rows.Open();
        while Rows.Read() do
            Actual += Rows.InvoiceNo + '/' + Rows.ShipmentNo + Seed.RowText(Rows.OrderType, Rows.OrderNo, Rows.AllDone, Rows.LineCount, Rows.HasDone, Rows.Flag) + '*' + Format(Rows.Orders) + ' ';
        Rows.Close();
        Assert.AreEqual('I1/SH1>1:O1[false,2,true,true]*2 ', Actual, 'the rows of the query');
    end;
}
