class Task < ApplicationRecord
  belongs_to :project
  validates :title, presence: true

  enum :status, [:todo, :in_progress, :done, :blocked]
end
