require 'debug'
require "awesome_print"

class App < Sinatra::Base
    register Sinatra::Reloader

    def db
      return @db if @db

      @db = SQLite3::Database.new(DB_PATH)
      @db.results_as_hash = true

      return @db
    end

    get '/todos' do    
        @todos = db.execute('SELECT * FROM todos')  
        ap @todos  
        erb(:'todos/index')
    end

    get '/todos/new' do
        erb(:'todos/new')
    end

    post '/todos' do
        name = params['name']
        description = params['description']
        db.execute('INSERT INTO todos (name, description) VALUES (?, ?)', [name, description])
        redirect('/todos')
    end

    post '/todos/:id/delete' do |id|
        db.execute("DELETE FROM todos WHERE id=?", [id])
        redirect("/todos")
    end

    get '/todos/:id/edit' do |id|
        @todo = db.execute('SELECT * FROM todos WHERE id = ?', [id]).first
        erb(:'todos/edit')
    end

    post '/todos/:id/update' do |id|
        name = params['name']
        description = params['description']
        if params['completed']
            completed = 1
        else  
            completed = 0
        end
        db.execute('UPDATE todos SET name = ?, description = ?, completed = ? WHERE id = ?', [name, description, completed, id])
        redirect("/todos")
    end

    get '/todos/:id' do |id|
        @todo  = db.execute('SELECT * FROM todos WHERE id = ?', [id]).first
        ap @todo
        erb(:'todos/show')
    end

end