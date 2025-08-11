//
//  ViewController.swift
//  Todoey
//
//  Created by Philipp Muellauer on 02/12/2019.
//  Copyright © 2019 App Brewery. All rights reserved.
//

import UIKit
import CoreData

class TodoListViewController: UITableViewController {
    var itemArray = [Item]()
    var selectedCategory: Category? {
        /// This block of code will be called when selectedCategory variable had initialized.
        didSet {
            loadItems()
        }
    }

    /// Get path to the Documents folder, create the Items.plist file there.
    let dataFilePath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent("Items.plist")

    /// Get access to the Core Data context using signletone of AppDelegate.
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext

    override func viewDidLoad() {
        super.viewDidLoad()
    }

    //MARK - TableView Datasource methods

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return itemArray.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ToDoItemCell", for: indexPath)
        let item = itemArray[indexPath.row]

        cell.textLabel?.text = item.title
        cell.accessoryType = item.done ? .checkmark : .none

        return cell
    }

    //MARK - TableView Delegate methods

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        itemArray[indexPath.row].done = !itemArray[indexPath.row].done

        self.saveItems()

        tableView.deselectRow(at: indexPath, animated: true)
    }

    //MARK: - Add new items

    @IBAction func addButtonPressed(_ sender: UIBarButtonItem) {
        let alert = UIAlertController(title: "Add new Todoey item", message: "", preferredStyle: .alert)

        var textField = UITextField()

        let action = UIAlertAction(title: "Add Item", style: .default) { action in
            if let todoeyText = textField.text {
                /// Pass the context to the Item constructor.
                let newItem = Item(context: self.context)
                newItem.title = todoeyText
                newItem.done = false
                newItem.parentCategory = self.selectedCategory

                self.itemArray.append(newItem)

                self.saveItems()
            }
        }

        alert.addTextField { alertTextField in
            alertTextField.placeholder = "Create new item"
            textField = alertTextField
        }

        alert.addAction(action)

        present(alert, animated: true, completion: nil)
    }

    //MARK: - Save data
    func saveItems() {
        do {
            /// Reuse context instance.
            try context.save()
        } catch {
            print("Error saving context \(error)")
        }

        /// Call reloadData is important to update the displayed data in the tableview.
        self.tableView.reloadData()
    }

    //MARK: - Load data

    /// Loads all items with default parameter value.
    func loadItems(with request: NSFetchRequest<Item> = Item.fetchRequest(), predicate: NSPredicate? = nil) {
        let categoryPredicate = NSPredicate(format: "parentCategory.name MATCHES %@", selectedCategory!.name!)

        if let additionalPredicate = predicate {
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [categoryPredicate, additionalPredicate])
        } else {
            request.predicate = categoryPredicate
        }

        do {
            /// Use context to read data from Core Data.
            itemArray = try context.fetch(request)
        } catch {
            print("Error when fetching data: \(error)")
        }

        /// Reload the table to show found results.
        tableView.reloadData()
    }
}

//MARK: - Search bar methods

extension TodoListViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        /// Search Core Data request.
        let request: NSFetchRequest<Item> = Item.fetchRequest()

        /// Create search request.
        let predicate = NSPredicate(format: "title CONTAINS[cd] %@", searchBar.text!)

        /// Setup sorting.
        request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]

        /// Perform search request.
        loadItems(with: request, predicate: predicate)
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchBar.text?.count == 0 {
            /// Reload items list when search term was erased.
            loadItems()

            /// Closes the keyboard.
            DispatchQueue.main.async {
                searchBar.resignFirstResponder()
            }
        }
    }
}

