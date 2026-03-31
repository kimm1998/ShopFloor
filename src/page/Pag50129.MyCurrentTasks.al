page 50129 "My Current Tasks"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "Prod. Order Routing Line";
    Caption = 'My Current Tasks';

    layout
    {
        area(Content)
        {
            repeater(Control19)
            {
                IndentationColumn = DescriptionIndent;
                IndentationControls = Description;
                ShowCaption = false;
                field("Prod. Order No."; Rec."Prod. Order No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the production order number.';
                }
                field("Operation No."; Rec."Operation No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the operation number.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the operation description.';
                }
                field("Work Center No."; Rec."Work Center No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the work center number.';
                }
                field("Remaining Quantity"; 0)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the remaining quantity to complete.';
                }
                field("Starting Date"; Rec."Starting Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the planned starting date.';
                }
                field(Priority; 100)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the priority of this operation.';
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        DescriptionIndent := 0;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        DescriptionIndent := 0;
    end;

  

    var
        DescriptionIndent: Integer;
}