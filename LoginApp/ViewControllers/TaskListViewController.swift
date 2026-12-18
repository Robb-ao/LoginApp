//
//  TaskListViewController.swift
//  LoginApp
//
//  Created by Mananas on 09/12/2026.
//

import UIKit
import FirebaseFirestore
import FirebaseAuth

class TaskListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    var toDoList: [ToDo] = []
    var listener: ListenerRegistration? = nil
    
    @IBOutlet weak var tableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchData()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        listener?.remove()
        listener = nil
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return toDoList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Task Cell", for: indexPath) as! TaskViewCell
        let item = toDoList[indexPath.row]
        cell.configure(with: item)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item = toDoList[indexPath.row]
        checkTask(task: item)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let task = toDoList[indexPath.row]
        
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [unowned self] _, _, completionHandler in
            self.presentDeleteAlert(for: task)
            completionHandler(true)
        }
        deleteAction.image = UIImage(systemName: "trash.fill")
        
        let editAction = UIContextualAction(style: .normal, title: "Edit") { [unowned self] _, _, completionHandler in
            self.presentEditAlert(for: task)
            completionHandler(true)
        }
        editAction.backgroundColor = .systemBlue
        editAction.image = UIImage(systemName: "pencil")
        
        let swipeActions = UISwipeActionsConfiguration(actions: [deleteAction, editAction])
        return swipeActions
    }
    
    @IBAction func addTaskMenuClicked(_ sender: Any) {
        let alertController = UIAlertController(title: "New Task", message: "What should be done?", preferredStyle: .alert)
        
        let submitAction = UIAlertAction(title: "Create", style: .default) { [unowned alertController, unowned self] _ in
            let taskTitle = alertController.textFields![0].text ?? ""
            self.createTask(title: taskTitle)
        }
        submitAction.isEnabled = false
        
        alertController.addTextField { textField in
            textField.placeholder = "Enter a task..."
            
            NotificationCenter.default.addObserver(forName: UITextField.textDidChangeNotification, object: textField, queue: .main) { _ in
                let text = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                let isEmpty = text.isEmpty
                
                submitAction.isEnabled = !isEmpty
                
                let messageText = isEmpty ? "Please enter a task before saving." : "What should be done?"
                let color: UIColor = isEmpty ? .systemRed : .label
                let attributedMessage = NSAttributedString(string: messageText, attributes: [.foregroundColor: color])
                alertController.setValue(attributedMessage, forKey: "attributedMessage")
            }
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        
        alertController.addAction(cancelAction)
        alertController.addAction(submitAction)
        
        present(alertController, animated: true)
    }
    
    func createTask(title: String) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        
        let db = Firestore.firestore()
        let userId = Auth.auth().currentUser!.uid
        do {
            let docRef = db.collection("ToDos").document()
            let task = ToDo(id: docRef.documentID, title: trimmedTitle, done: false, userId: userId)
            try docRef.setData(from: task)
        } catch let error {
            print("Error writing to do Firestore: \(error)")
        }
    }
    
    func checkTask(task: ToDo) {
        let db = Firestore.firestore()
        var task = task
        task.done = !task.done
        
        do {
            try db.collection("ToDos").document(task.id).setData(from: task)
            print("Document successfully written!")
        } catch {
            print("Error writing document: \(error)")
        }
    }
    
    func editTask(task: ToDo, newTitle: String) {
        let trimmedTitle = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        
        let db = Firestore.firestore()
        var updatedTask = task
        updatedTask.title = trimmedTitle
        
        do {
            try db.collection("ToDos").document(updatedTask.id).setData(from: updatedTask)
            print("Document successfully updated!")
        } catch {
            print("Error updating document: \(error)")
        }
    }
    
    func deleteTask(task: ToDo) {
        let db = Firestore.firestore()
        Task {
            do {
                try await db.collection("ToDos").document(task.id).delete()
            } catch {
                print("Error removing document: \(error)")
            }
        }
    }
    
    func presentEditAlert(for task: ToDo) {
        let alertController = UIAlertController(title: "Edit Task", message: "Update task title", preferredStyle: .alert)
        
        let saveAction = UIAlertAction(title: "Save", style: .default) { [unowned alertController, unowned self] _ in
            let newTitle = alertController.textFields?.first?.text ?? ""
            self.editTask(task: task, newTitle: newTitle)
        }
        
        alertController.addTextField { textField in
            textField.text = task.title
            textField.clearButtonMode = .whileEditing
            
            NotificationCenter.default.addObserver(forName: UITextField.textDidChangeNotification, object: textField, queue: .main) { _ in
                let text = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                let isEmpty = text.isEmpty
                
                saveAction.isEnabled = !isEmpty
                
                let messageText = isEmpty ? "Please enter a task before saving." : "Update task title"
                let color: UIColor = isEmpty ? .systemRed : .label
                let attributedMessage = NSAttributedString(string: messageText, attributes: [.foregroundColor: color])
                alertController.setValue(attributedMessage, forKey: "attributedMessage")
            }
        }
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        
        alertController.addAction(cancelAction)
        alertController.addAction(saveAction)
        
        present(alertController, animated: true)
    }
    
    func presentDeleteAlert(for task: ToDo) {
        let alertController = UIAlertController(title: "Delete Task", message: "Are you sure you want to delete \"\(task.title)\"?", preferredStyle: .alert)
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        
        let deleteAction = UIAlertAction(title: "Delete", style: .destructive) { [unowned self] _ in
            self.deleteTask(task: task)
        }
        
        alertController.addAction(cancelAction)
        alertController.addAction(deleteAction)
        
        present(alertController, animated: true)
    }
    
    func fetchData() {
        let db = Firestore.firestore()
        let userId = Auth.auth().currentUser!.uid
        
        let snapshotListener = db.collection("ToDos").whereField("userId", isEqualTo: userId).addSnapshotListener { querySnapshot, error in
            guard let documents = querySnapshot?.documents else {
                print("Error fetching documents: \(error!)")
                return
            }
            
            var items: [ToDo] = []
            
            do {
                for document in documents {
                    let item = try document.data(as: ToDo.self)
                    items.append(item)
                    print("\(document.documentID) => \(document.data())")
                }
            } catch {
                print("Error getting documents: \(error)")
            }
            
            self.toDoList = items
            self.tableView.reloadData()
        }
        
        listener?.remove()
        listener = snapshotListener
    }
}

