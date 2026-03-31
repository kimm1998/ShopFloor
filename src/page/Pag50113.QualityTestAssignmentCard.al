page 50113 "Quality Test Assignment Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "Quality Test Assignment";
    Caption = 'Quality Test Assignment';

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
                field("Entry Type"; Rec."Entry Type")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies whether this assignment is for an Item, Item Category, Work Center, or Operation.';
                }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies the number of the item, item category, work center, or operation.';
                }
                field("Item No"; Rec."Item Filter")
                {
                    ToolTip = 'Specifies the value of the Item No field.', Comment = '%';
                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        EdititemFilter;
                    end;
                }
                field(Model; Rec."Model Filter")
                {
                    ToolTip = 'Specifies the value of the Model field.', Comment = '%';
                    Caption = 'Family Filter';
                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        EditFamilyFilter;
                    end;
                }
                field("Work Center"; Rec."Work Center Filter")
                {
                    ToolTip = 'Specifies the value of the Work Center field.', Comment = '%';
                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        EditWorkcenterFilter;
                    end;
                }

               
                field("Test Code"; Rec."Test Code")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies the quality test code.';
                }
            }

            group(Parameters)
            {
                Caption = 'Parameters';
                field("Mandatory"; Rec."Mandatory")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies whether this test is mandatory for this assignment.';
                }
                field("Sampling Frequency %"; Rec."Sampling Frequency %")
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies how often this test should be performed for this assignment (100% = always).';
                }
            }
            part(Tests; "Quality Test Assignment Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Assignerment No." = field("No.");
            }
        }
    }

    var
        Item: Record Item;
        ItemCategory: Record "Item Category";
        WorkCenter: Record "Work Center";
        RoutingLine: Record "Routing Line";

    Local procedure EditItemFilter()
    var
        FilterPageBuilder: FilterPageBuilder;
        RequisitionLine: Record "Requisition Line";
    begin
        FilterPageBuilder.AddTable('Item', 27);
        FilterPageBuilder.PageCaption := 'Item' + ' Filter';
        if rec."Item Filter" <> '' then
            FilterPageBuilder.SetView('Item', rec."Item Filter");
        if FilterPageBuilder.RunModal() then
            rec."Item Filter" := FilterPageBuilder.GetView('Item');
        rec.Modify(false);
    end;

    Local procedure EditWorkCenterFilter()
    var
        FilterPageBuilder: FilterPageBuilder;
        RequisitionLine: Record "Requisition Line";
    begin
        FilterPageBuilder.AddTable('Work Center', 99000754);
        FilterPageBuilder.PageCaption := 'Work Center' + ' Filter';
        if rec."Work Center Filter" <> '' then
            FilterPageBuilder.SetView('Work Center', rec."Work Center Filter");
        if FilterPageBuilder.RunModal() then
            rec."Work Center Filter" := FilterPageBuilder.GetView('Work Center');
        rec.Modify(false);
    end;

    Local procedure EditFamilyFilter()
    var
        FilterPageBuilder: FilterPageBuilder;
        RequisitionLine: Record "Requisition Line";
    begin
        FilterPageBuilder.AddTable('Family', Database::Family);
        FilterPageBuilder.PageCaption := 'Family' + ' Filter';
        if rec."Model Filter" <> '' then
            FilterPageBuilder.SetView('Family', rec."Model Filter");
        if FilterPageBuilder.RunModal() then
            rec."Model Filter" := FilterPageBuilder.GetView('Family');
    end;
}