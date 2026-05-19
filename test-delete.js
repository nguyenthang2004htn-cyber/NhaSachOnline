const fetch = require('node-fetch');

const testDelete = async () => {
    try {
        // First, get all books to find an ID
        const getRes = await fetch('http://localhost:3000/api/books');
        const books = await getRes.json();
        
        if (books.length === 0) {
            console.log("No books to delete.");
            return;
        }
        
        const idToDelete = books[0].id;
        console.log(`Attempting to delete book with ID: ${idToDelete}`);
        
        const delRes = await fetch(`http://localhost:3000/api/books/${idToDelete}`, {
            method: 'DELETE'
        });
        
        const result = await delRes.json();
        console.log("Response status:", delRes.status);
        console.log("Response body:", result);
    } catch (err) {
        console.error("Error during delete test:", err);
    }
};

testDelete();
