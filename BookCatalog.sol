//SPDX-License-Identifier: GPL-3.0

pragma solidity ^0.8.0;
contract BookCatalog {
    
    struct Book {
        uint256 id;          // Unique identifier for the book
        string title;        // Book title
        string author;       // Author name
        string isbn;         // ISBN number
        uint256 publishedYear;// Publication year
        string genre;        // Book genre
        bool isAvailable;    // Availability status
        address addedBy;     
        uint256 timestamp;   
    }
    
    //STATE VARIABLES
    mapping(uint256 => Book) public books;
    
    mapping(address => uint256[]) public userBooks;
    
    uint256 public totalBooks;
    
    address public owner;
    
    //EVENTS 
    
    event BookAdded(uint256 indexed bookId, string title, string author, address indexed addedBy);
    event BookUpdated(uint256 indexed bookId, string title, string author);
    event BookAvailabilityChanged(uint256 indexed bookId, bool isAvailable);
    
    //MODIFIERS 
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Only the owner can call this function.");
        _;
    }
    
    modifier bookExists(uint256 _bookId) {
        require(books[_bookId].id != 0, "Book does not exist.");
        _;
    }
    
    modifier onlyBookAdder(uint256 _bookId) {
        require(books[_bookId].addedBy == msg.sender, "Only the book adder can call this function.");
        _;
    }
    
    //CONSTRUCTOR

    constructor() {
        owner = msg.sender;
    }
    
    //WRITE FUNCTIONS 
    
  function addBook(
    string memory _title,
    string memory _author,
    string memory _isbn,
    uint256 _publishedYear,
    string memory _genre,
    address _userAddress
) public {
    require(_userAddress != address(0), "Invalid user address");
    totalBooks++;
    books[totalBooks] = Book({
        id: totalBooks,
        title: _title,
        author: _author,
        isbn: _isbn,
        publishedYear: _publishedYear,
        genre: _genre,
        isAvailable: true,
        addedBy: _userAddress,
        timestamp: block.timestamp
    });
    userBooks[_userAddress].push(totalBooks);
    emit BookAdded(totalBooks, _title, _author, _userAddress);
} 
    function updateBook(
        uint256 _bookId,
        string memory _title,
        string memory _author,
        string memory _isbn,
        uint256 _publishedYear,
        string memory _genre
    ) public bookExists(_bookId) onlyBookAdder(_bookId) {
        Book storage bookToUpdate = books[_bookId];
        
        bookToUpdate.title = _title;
        bookToUpdate.author = _author;
        bookToUpdate.isbn = _isbn;
        bookToUpdate.publishedYear = _publishedYear;
        bookToUpdate.genre = _genre;
        
        emit BookUpdated(_bookId, _title, _author);
    }
    
    function toggleBookAvailability(uint256 _bookId) 
        public 
        bookExists(_bookId) 
        onlyBookAdder(_bookId) 
    {
        Book storage bookToToggle = books[_bookId];
        bookToToggle.isAvailable = !bookToToggle.isAvailable;
        
        emit BookAvailabilityChanged(_bookId, bookToToggle.isAvailable);
    }
    
    function removeBook(uint256 _bookId) public bookExists(_bookId) onlyBookAdder(_bookId) {
        uint256 userBookIndex;
        bool found = false;
        for (uint i = 0; i < userBooks[msg.sender].length; i++) {
            if (userBooks[msg.sender][i] == _bookId) {
                userBookIndex = i;
                found = true;
                break;
            }
        }
        
        if (found) {
            userBooks[msg.sender][userBookIndex] = userBooks[msg.sender][userBooks[msg.sender].length - 1];
            userBooks[msg.sender].pop();
        }
        
        delete books[_bookId];
    }
    
    // READ FUNCTIONS 
    
    function getBook(uint256 _bookId) public view bookExists(_bookId) returns (Book memory) {
        return books[_bookId];
    }
    
    
    function getUserBooks(address _userAddress) public view returns (uint256[] memory) {
        return userBooks[_userAddress];
    }
    
    function getTotalBooks() public view returns (uint256) {
        return totalBooks;
    }
    
    
    function getAvailableBooksCount() public view returns (uint256) {
        uint256 availableCount = 0;
        for (uint i = 1; i <= totalBooks; i++) {
            // Check if the book exists and is available
            if (books[i].id != 0 && books[i].isAvailable) {
                availableCount++;
            }
        }
        return availableCount;
    }
    
    function searchBooksByGenre(string memory _genre) public view returns (Book[] memory) {
        Book[] memory results = new Book[](totalBooks);
        uint256 count = 0;
        
        for (uint i = 1; i <= totalBooks; i++) {
            if (books[i].id != 0 &&
                keccak256(abi.encodePacked(books[i].genre)) == keccak256(abi.encodePacked(_genre))
            ) {
                results[count] = books[i];
                count++;
            }
        }
        
        
        Book[] memory finalResults = new Book[](count);
        for (uint j = 0; j < count; j++) {
            finalResults[j] = results[j];
        }
        
        return finalResults;
    }
}