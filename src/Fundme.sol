//Get funds from users
//Withdraw funds
//Set a minimum funding value in USD

//SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

// 7 triaged to improve learning
//1.    Limit self-Triage to 15/20 minutes
//2.    Don't be afraid to ask AI, but dont skip learning
//2.1   Beware Hallucinations.!!!
//3.    Use the forums!!!
//4.    Google the exact error
//5.    Post in stack exchange or peeranha
//6.    Posting an issue on github/git

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {PriceConverter} from "./PriceConverter.sol";
//AgreegatorV3Interface = Interface that represents a Chainlink Price Feed หรือใบเมนูของ address นั้นๆ

error FundMe_NotOwner();

//769675 transaction cost
//So use => Constant, immutable
contract FundMe {
    using PriceConverter for uint256; //

    uint256 public constant MINIMUM_USD = 5e18;
    //21,415 gas -constant
    //23515 gas -non constant
    //21,415 * 269000000 = in minimum USD cost
    //คือมันต่างเยอะเยอะมาก

    AggregatorV3Interface private s_priceFeed;

    address[] private s_funders;
    mapping(address funder => uint256 amountFunded)
        private s_addressToAmountFunded;

    address private immutable i_owner;

    //immutable =>      gas cost 21508
    //non-immutable =>  gas cost 23644

    constructor(address priceFeed) {
        //In RemixIDE, we see it to input the priceFeed address คือต้องใส่ address ตอน deploy contract
        //มันคือ function ที่จะทำงานตอน deploy contract เท่านั้น หรือ function เเรกเกิด
        //สาเหตุที่ใช้ constructor เพราะอยากกำหนด owner ตอน deploy contract เลย
        //1.ทำงานครั้งเดียว 2.เรียกซ้ำไม่ได้ 3.มีไว้ ตั้งค่าเริ่มต้น
        i_owner = msg.sender; // whoever deploys this contract becomes the owner
        s_priceFeed = AggregatorV3Interface(priceFeed);
    }

    function fund() public payable {
        //msg.value.getConversionRate(); //msg.value => uint256  pass inside => getConversionRate()
        // msg.value(uint) shows: number of wei sent with the message
        //บันทัดล่างจะสื่อว่า msg.value ที่เป็น uint256 can call getConversionRate ซึ่ง msg.value คือ ethAmount ใน getConversionRate
        require(
            msg.value.getConversionRate(s_priceFeed) >= MINIMUM_USD,
            "You need to spend more ETH!"
        ); //1e18 = 1 ETH =10^8 wei // To require minimum fund to deposit money(ETH)
        s_funders.push(msg.sender);
        s_addressToAmountFunded[msg.sender] =
            s_addressToAmountFunded[msg.sender] +
            msg.value;

        //What is a revert?
        //Ans Undo actions that have been done, and send the remaining gas back
    }

    function getVersion() public view returns (uint256) {
        return s_priceFeed.version();
    }

    modifier onlyOwner() {
        _onlyOwner(); //call the internal function for gas savings
        _;
    }

    function _onlyOwner() internal view {
        if (msg.sender != i_owner) {
            revert FundMe_NotOwner();
        }
    }

    function cheaperWithdraw() public onlyOwner {
        address[] memory funders = s_funders;
        uint256 fundersLength = s_funders.length;
        //for loop
        //for (/* starting index, ending index, step amount */)
        for (
            uint256 funderIndex = 0;
            funderIndex < fundersLength;
            funderIndex++
        ) {
            address funder = funders[funderIndex];
            s_addressToAmountFunded[funder] = 0; //reset amountFunded to 0
        }
        s_funders = new address[](0); //reset array to empty array]
        //actually withdraw the funds
        (bool callSuccess, ) = payable(msg.sender).call{
            value: address(this).balance
        }("");
        require(callSuccess, "call failed");
    }

    function withdraw() public onlyOwner {
        //for loop
        //for (/* starting index, ending index, step amount */)
        for (
            uint256 funderIndex = 0;
            funderIndex < s_funders.length;
            funderIndex++
        ) {
            address funder = s_funders[funderIndex];
            s_addressToAmountFunded[funder] = 0; //reset amountFunded to 0
        }
        s_funders = new address[](0); //reset array to empty array]
        //actually withdraw the funds
        //1.transfer 2.send 3.call

        //  //transfer
        // payable(msg.sender).transfer(address(this).balance);

        //  //send
        // bool sendSuccess = payable(msg.sender).send(address(this).balance);
        // require(sendSuccess, "Send Failed");

        //  //call
        (bool callSuccess, ) = payable(msg.sender).call{
            value: address(this).balance
        }(""); //ข้างในคือรับเงินเเล้วจะทำไรต่อก็ใส่ในวงเล็บนี้ เช่นใส่พวก function เรียกใช้
        require(callSuccess, "Call Failed");
    }

    // Explainer from: https://solidity-by-example.org/fallback/
    //Ether is sent to contract
    //      is msg.data empty?
    //          /   \
    //         yes  no
    //         /      \
    //    receive()   fallback()
    //      /   \
    //    yes    no
    //   /        \
    //receive()  fallback()

    receive() external payable {
        //external like transfer on metamask
        fund();
    }

    fallback() external payable {
        //when someone sends data that does not match any function
        fund();
    }

    /**
     * view / pure functions (Getters)
     */

    function getAddressToAmountFunded(
        address fundingAddress
    ) external view returns (uint256) {
        return s_addressToAmountFunded[fundingAddress];
    }

    function getFunder(uint256 index) external view returns (address) {
        return s_funders[index];
    }

    function getOwner() external view returns (address) {
        return i_owner;
    }
}

// Concepts we didn't cover yet (will cover in later sections)
// 1. Enum
// 2. Events
// 3. Try / Catch
// 4. Function Selector
// 5. abi.encode / decode
// 6. Hash with keccak256
// 7. Yul / Assembly
