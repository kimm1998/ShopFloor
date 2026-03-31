page 50137 "Time Sheet Factbox"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "Shop Time Sheet";
    Caption = 'Time Sheet';

    layout
    {
        area(Content)
        {
            
                field("Production Order Quantity"; Rec."Production Order Quantity")
                {
                    ToolTip = 'Specifies the original production order quantity.';
                }
                field("Received Quantity"; Rec."Received Quantity")
                {
                    ToolTip = 'Specifies the quantity received from previous operation.';
                }
                field("Finished Quantity"; Rec."Finished Quantity")
                {
                    ToolTip = 'Enter the quantity successfully finished in this operation.';
                }
            
        }
    }
}