class Website < ApplicationRecord
  has_many :documents, dependent: :destroy
end
